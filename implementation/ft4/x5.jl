# X-5 (W-192 FT-4): what the package check costs.
#     julia --project=env-<label> x5.jl <package> <module> <label>
# - the package's precompile without the check and with it (`JULIA_TW_PACKAGE_CHECK=<module>`: the module checked at
#   its end as in warn mode), each a process of its own, twice; the image's files and their sizes;
# - an edit of one method: `check_method(m)` of one entry, the check an edit runs alone, twice;
# - the module's check in the session (`check_fully_typed(M; own = true)`), twice, then once under the profiler: the
#   share of the samples in the compiler, in the library and elsewhere, and the top frames.
using TraitWorld, Profile
pkg, modname, label = ARGS[1], ARGS[2], ARGS[3]
id = Base.identify_package(pkg)
J = joinpath(Sys.BINDIR, "julia")
proj = Base.active_project()
out = String[]
say(x...) = (s = string(x...); println(s); push!(out, s))
say("X-5 ", label, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ",
    readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), "; node ", gethostname(), "; load ",
    strip(read("/proc/loadavg", String)), "; threads ", Threads.nthreads())

function precompile_once(check::Bool)
    env = copy(ENV)
    check ? (env["JULIA_TW_PACKAGE_CHECK"] = modname) : delete!(env, "JULIA_TW_PACKAGE_CHECK")
    code = "t = time(); p = Base.compilecache(Base.identify_package(\"$pkg\")); println(\"TIME \", time() - t); println(\"FILES \", join(p isa Tuple ? collect(p) : [p], \" \"))"
    cmd = setenv(`$J --startup-file=no --project=$proj -e $code`, env)
    txt = read(pipeline(cmd; stderr = stdout), String)
    t = parse(Float64, match(r"TIME ([0-9.]+)", txt).captures[1])
    files = split(match(r"FILES (.*)", txt).captures[1])
    sizes = [isfile(f) ? filesize(f) : 0 for f in files]
    chk = [l for l in split(txt, '\n') if startswith(l, "[package check]")]
    return t, sizes, chk
end
for check in (false, true, false, true)
    t, sizes, chk = precompile_once(check)
    say("precompile ", check ? "with" : "without", " the check: ", round(t; digits = 1), " s; image files ", sizes, " bytes",
        isempty(chk) ? "" : string("; ", join(chk, " ")))
end

@eval using $(Symbol(pkg))
M = Core.eval(Main, Meta.parse(pkg == modname ? pkg : string(pkg, ".", modname)))::Module
entries = TraitWorld.package_entries(M; own = true)
say("entries of ", M, ": ", length(entries))
# an edit: one entry, the first public method with a trait argument where there is one
m = something(findfirst(e -> any(p -> TraitWorld._trait_of(p) !== nothing, Base.unwrap_unionall(e.sig).parameters[2:end]), entries), 1)
m = entries[m]
for i in 1:2
    t = @elapsed c = check_method(m)
    say("an edit's check, ", m.name, " (", basename(string(m.file)), ":", m.line, "): ", round(t; digits = 2), " s, fully typed ", isfullytyped(c))
end
for i in 1:2
    t = @elapsed r = check_fully_typed(M; own = true)
    say("the module's check in the session: ", round(t; digits = 1), " s; ", length(r.methods), " entries, ",
        count(c -> !isfullytyped(c), r.methods), " not fully typed; surface faults ", length(r.faults))
end
Profile.init(; n = 10^7, delay = 0.005)
Profile.clear()
@profile check_fully_typed(M; own = true)
data = Profile.fetch()
lidict = Profile.getdict(data)
# each sample's frames: the share of samples with a frame in the compiler, in the library, by the library's file
nsamp = 0; incc = 0; inlib = 0
byfile = Dict{String,Int}()
let cur = Set{String}()
    for ip in data
        if ip == 0
            if !isempty(cur)
                global nsamp += 1
                any(f -> occursin("Compiler/src", f), cur) && (global incc += 1)
                any(f -> occursin("ft1-tw/src", f), cur) && (global inlib += 1)
                for f in cur
                    (occursin("Compiler/src", f) || occursin("ft1-tw/src", f)) && (byfile[f] = get(byfile, f, 0) + 1)
                end
            end
            empty!(cur)
            continue
        end
        for fr in get(lidict, ip, Base.StackTraces.StackFrame[])
            push!(cur, string(fr.file))
        end
    end
end
say("profile: ", nsamp, " samples; with a frame in the compiler ", round(100incc / max(nsamp, 1); digits = 1),
    " %, in the library ", round(100inlib / max(nsamp, 1); digits = 1), " %")
for (f, n) in first(sort!(collect(byfile); by = x -> -x[2]), 25)
    say("   ", lpad(round(100n / max(nsamp, 1); digits = 1), 5), " %  ", replace(f, r".*/(Compiler/src|ft1-tw/src)/" => s"\1/"))
end
io = IOBuffer()
Profile.print(IOContext(io, :displaysize => (2000, 250)); format = :flat, sortedby = :count, C = false, mincount = 50)
write(joinpath(@__DIR__, "logs", "x5-profile-$label.txt"), String(take!(io)))
write(joinpath(@__DIR__, "logs", "x5-$label.txt"), join(out, "\n") * "\n")
