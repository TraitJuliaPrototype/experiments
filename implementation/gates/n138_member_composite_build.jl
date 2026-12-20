# Gate (traits §16, §5.10; compiler §7.6, §10.4; open issue 336): a closed build refuses a program whose code reaches a
# member whose check fails through a composite position of a method's signature, naming the member and its check's
# failure; the control, members whose checks pass through the same positions, builds and its binary prints its session's
# output. As trimmed builds (`--trim=safe`, the tree's `juliac-buildscript.jl`), the library's image written first, so
# that the build's process loads the library from its image (else the gate tests nothing). `../w336/prog/positions_build.jl`,
# built once per way (the way read from `W336_WAY` where the program loads):
#   - `uarg` (`ug(x::Union{Nothing, Grow})`), `tfield` (a field typed `Tuple{Grow, Int}`), `vecw` (`Vector{<:Grow}`):
#     refused, the member `FW{Int64}` named (on `next` each built with 0 errors and its binary printed `1.5`); a binary,
#     where one is made, never prints a value outside the declared `Int`;
#   - the control `good`: builds, and its binary prints `10` as its session does.
# Each build under 6 GB and 600 s (`../w194/guard.jl`).
#     julia --project=<TraitWorld> n138_member_composite_build.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIBDIR = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const SYS = joinpath(LIBDIR, "julia", "sys.so")
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w336", "prog", "positions_build.jl")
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
function build(w)
    o = joinpath(dir, w * "-o.a")
    e = copy(env); e["W336_WAY"] = w
    cmd = setenv(`$J -t 1 -J $SYS --startup-file=no --history-file=no --project=$PROJ --output-o $o --output-incremental=no
                  --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $PROG --output-exe true`, e)
    status, peak, dt, log = guarded(cmd; rss_mb = 6000, seconds = 600)
    lines = split(log, '\n')
    from_image = any(l -> startswith(l, "build process:") && occursin(r"loaded from: \S+\.ji", l), lines)
    println(w, ": build ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB; the library from its image: ", from_image)
    from_image || push!(fails, "$w: the build's process did not load the library from its image: the gate tests nothing")
    for l in lines
        (startswith(l, "build process:") || occursin(r"^(Verifier error|Error|Warning) #", l) || startswith(l, "member checks:") || occursin("failed its check", l)) &&
            println("    ", first(l, 240))
    end
    status in (:ok, :failed) || push!(fails, "$w: the build does not end: $status after $(round(dt, digits = 1)) s, peak $peak MB")
    exe = nothing
    if status === :ok && isfile(o)
        exe = joinpath(dir, w)
        run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIBDIR -L$(joinpath(LIBDIR, "julia"))
             -Wl,-rpath,$LIBDIR -Wl,-rpath,$(joinpath(LIBDIR, "julia")) $FLAGS -ljulia-internal`)
    end
    return status, lines, exe
end
binout(exe, args) = strip(read(ignorestatus(`sh -c "$exe $args 2>&1"`), String))
for w in ("uarg", "tfield", "vecw")
    status, lines, exe = build(w)
    named = any(l -> occursin("FW{Int64}", l) && occursin("Grow", l) && occursin(r"failed its check|fails its check", l), lines)
    println("    $w: the member's failure named: ", named)
    if exe !== nothing
        out = binout(exe, "a b c")
        println("    $w binary: ", first(replace(out, '\n' => ' '), 200))
        push!(fails, "$w: the build compiled the faulty member's use (0 errors)" * (named ? "" : ", without naming its failure"))
        occursin(r"^\s*-?\d+\.\d+\s*$"m, out) && push!(fails, "$w: the binary printed a value outside the declared `Int`: $(first(out, 80))")
    elseif status === :failed
        named || push!(fails, "$w: the build was refused without naming the member and its check's failure")
    end
end
status, lines, exe = build("good")
if exe === nothing
    push!(fails, "good: the control did not build ($status)")
else
    o3 = binout(exe, "a b c")
    println("    good binary: '", o3, "'")
    o3 == "10" || push!(fails, "good: the binary prints '$o3', not 10")
end
rm(dir; recursive = true, force = true)
isempty(fails) || error("n138_member_composite_build: " * join(fails, "; "))
println("n138_member_composite_build: OK")
