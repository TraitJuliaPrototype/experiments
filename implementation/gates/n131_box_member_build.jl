# Gate (traits §16, §5.10, §7.7; compiler §7.6, §10.4; open issue 316): a closed build refuses an explicit box of a member
# whose check fails, naming the member and its check's failure, as at the other ways of reaching it; a box at members whose
# checks pass builds and its binary prints its session's output. As trimmed builds (`--trim=safe`, the tree's
# `juliac-buildscript.jl`), the library's image written first, so that the build's process loads the library from its
# image (else the gate tests nothing):
#   - `../w316/prog/box.jl`: `gsz(Dynamic{Grow}(FW(n)))`, `FW{P}`'s `gsz` returning a `Float64` where `Int` is declared:
#     refused, the member named (on `next` it built with 0 errors and its binary printed `1.5`); a binary, where one is
#     made, never prints a value outside the declared `Int`;
#   - the control `../w316/prog/goodbox.jl`: the box at `GW{P}` or `HW{P}`, whose checks pass: builds, and the binary
#     prints `2` and `3` as its session does.
# Each build under 6 GB and 600 s (`../w194/guard.jl`).
#     julia --project=<TraitWorld> n131_box_member_build.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIBDIR = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const SYS = joinpath(LIBDIR, "julia", "sys.so")
const IMPL = normpath(joinpath(@__DIR__, ".."))
include(joinpath(IMPL, "w194", "guard.jl"))
const PROJ = dirname(Base.active_project())
fails = String[]
dir = mktempdir()
depot = joinpath(dir, "depot")
env = copy(ENV)
env["JULIA_DEPOT_PATH"] = depot * ":" * join(DEPOT_PATH, ":")
env["JULIA_PKG_OFFLINE"] = "true"
env["JULIA_MEMBER_CHECKS_REPORT"] = "1"
pc = run(setenv(ignorestatus(`$J -t 1 -J $SYS --startup-file=no --project=$PROJ
                              -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])'`), env))
pc.exitcode == 0 || push!(fails, "the library's image was not written (exit $(pc.exitcode))")
const FLAGS = split(read(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`, String))
function build(name)
    prog = joinpath(IMPL, "w316", "prog", name * ".jl")
    o = joinpath(dir, name * "-o.a")
    cmd = setenv(`$J -t 1 -J $SYS --startup-file=no --history-file=no --project=$PROJ --output-o $o --output-incremental=no
                  --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $prog --output-exe true`, env)
    status, peak, dt, log = guarded(cmd; rss_mb = 6000, seconds = 600)
    lines = split(log, '\n')
    from_image = any(l -> startswith(l, "build process:") && occursin(r"loaded from: \S+\.ji", l), lines)
    println(name, ": build ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB; the library from its image: ", from_image)
    for l in lines
        (startswith(l, "build process:") || occursin(r"^(Verifier error|Error|Warning) #", l) ||
         startswith(l, "member checks:") || occursin("failed its check", l)) && println("    ", first(l, 240))
    end
    from_image || push!(fails, "$name: the build's process did not load the library from its image: the gate tests nothing")
    status in (:ok, :failed) || push!(fails, "$name: the build does not end: $status after $(round(dt, digits = 1)) s, peak $peak MB")
    exe = nothing
    if status === :ok && isfile(o)
        exe = joinpath(dir, name)
        run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIBDIR -L$(joinpath(LIBDIR, "julia"))
             -Wl,-rpath,$LIBDIR -Wl,-rpath,$(joinpath(LIBDIR, "julia")) $FLAGS -ljulia-internal`)
    end
    return status, lines, exe
end
binout(exe, args) = strip(read(ignorestatus(`sh -c "$exe $args 2>&1"`), String))
# the box of a failed member
status, lines, exe = build("box")
named = any(l -> occursin("FW{Int64}", l) && occursin("Grow", l) && occursin(r"failed its check|fails its check", l), lines)
println("    box: the member's failure named: ", named)
if exe !== nothing
    out = binout(exe, "a b c")
    println("    box binary: ", first(replace(out, '\n' => ' '), 200))
    push!(fails, "box: the build compiled the faulty member's box (0 errors)" * (named ? "" : ", without naming its failure"))
    occursin(r"^\s*-?\d+\.\d+\s*$"m, out) && push!(fails, "box: the binary printed a value outside the declared `Int`: $(first(out, 80))")
elseif status === :failed
    named || push!(fails, "box: the build was refused without naming the member and its check's failure")
end
# the control: boxes at members whose checks pass
status, lines, exe = build("goodbox")
if exe === nothing
    push!(fails, "goodbox: the control did not build ($status)")
else
    o1, o3 = binout(exe, "a"), binout(exe, "a b c")
    println("    goodbox binary: '", o1, "' '", o3, "'")
    (o1 == "2" && o3 == "3") || push!(fails, "goodbox: the binary prints '$o1' and '$o3', not 2 and 3")
end
rm(dir; recursive = true, force = true)
isempty(fails) || error("n131_box_member_build: " * join(fails, "; "))
println("n131_box_member_build: OK")
