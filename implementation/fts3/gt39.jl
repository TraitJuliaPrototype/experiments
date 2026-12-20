# E-582 (W-192 FT-S2; GT-39; as E-578): a package's precompile with and without the package check, as E-577's X-5 (../ft4/x5.jl)
# without its session and profile parts. Each precompile a process of its own; two runs each, alternating; a warm-up
# first, so that the dependencies' images exist and only the package itself is compiled in a timed run.
#     julia --project=<env> gt39.jl <package> <module> <label>
pkg, modname, label = ARGS[1], ARGS[2], ARGS[3]
J = joinpath(Sys.BINDIR, "julia")
proj = Base.active_project()
lib = dirname(dirname(Base.locate_package(Base.identify_package("TraitWorld"))))
println("E-582 ", label, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $lib rev-parse --short HEAD`),
        " (", lib, "); node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)), "; threads ", Threads.nthreads())
run(pipeline(`$J --startup-file=no --project=$proj -e "using $pkg"`; stdout = devnull, stderr = devnull))
function precompile_once(check::Bool)
    env = copy(ENV)
    check ? (env["JULIA_TW_PACKAGE_CHECK"] = modname) : delete!(env, "JULIA_TW_PACKAGE_CHECK")
    code = "t = time(); p = Base.compilecache(Base.identify_package(\"$pkg\")); println(\"TIME \", time() - t); println(\"FILES \", join(p isa Tuple ? collect(p) : [p], \" \"))"
    txt = read(pipeline(setenv(`$J --startup-file=no --project=$proj -e $code`, env); stderr = stdout), String)
    m = match(r"TIME ([0-9.]+)", txt)
    m === nothing && (println(first(txt, 2000)); error("no time"))
    files = split(match(r"FILES (.*)", txt).captures[1])
    sizes = [isfile(f) ? filesize(f) : 0 for f in files]
    chk = [l for l in split(txt, '\n') if startswith(l, "[package check]")]
    return parse(Float64, m.captures[1]), sizes, chk
end
for check in parse.(Bool, split(get(ENV, "GT39_SEQ", "false true false true")))
    t, sizes, chk = precompile_once(check)
    println("precompile ", check ? "with" : "without", " the check: ", round(t; digits = 1), " s; image files ", sizes, " bytes",
            isempty(chk) ? "" : string("; ", join(chk, " ")))
end
println("load after: ", strip(read("/proc/loadavg", String)))
