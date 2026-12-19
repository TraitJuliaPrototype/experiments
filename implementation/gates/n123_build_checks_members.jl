# Gate (traits §16, §5.10; compiler §7.6, §10.1; open issue 312): a closed build checks the members of its program
# where it loads the library from its image. E-633's program (`../w197/prog/faultmember.jl`: `FW{P}` a member of `Grow`
# by its pattern, its `gsz` returning a `Float64` where `Int` is declared, used by `gtwice`, a method at the set) as a
# trimmed build (`--trim=safe`, the tree's `juliac-buildscript.jl`), the library's image written first: the build's
# process must load the library from its image (else the gate tests nothing), and the build must refuse the member,
# naming it and its check's failure, or report it; a binary, where one is made, never prints a value outside the
# declared `Int`. The build under 6 GB and 600 s (`../w194/guard.jl`).
#     julia --project=<TraitWorld> n123_build_checks_members.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIBDIR = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const SYS = joinpath(LIBDIR, "julia", "sys.so")
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w197", "prog", "faultmember.jl")
include(joinpath(IMPL, "w194", "guard.jl"))
const PROJ = dirname(Base.active_project())
fails = String[]
dir = mktempdir()
# the library's image, in a depot of the gate's own stacked before the inherited ones (nothing is written where an
# inherited depot already holds a valid image)
depot = joinpath(dir, "depot")
env = copy(ENV)
env["JULIA_DEPOT_PATH"] = depot * ":" * join(DEPOT_PATH, ":")
env["JULIA_PKG_OFFLINE"] = "true"
env["JULIA_MEMBER_CHECKS_REPORT"] = "1"
pc = run(setenv(ignorestatus(`$J -t 1 -J $SYS --startup-file=no --project=$PROJ
                              -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])'`), env))
pc.exitcode == 0 || push!(fails, "the library's image was not written (exit $(pc.exitcode))")
o = joinpath(dir, "faultmember-o.a")
cmd = setenv(`$J -t 1 -J $SYS --startup-file=no --history-file=no --project=$PROJ --output-o $o --output-incremental=no
              --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $PROG --output-exe true`, env)
status, peak, dt, log = guarded(cmd; rss_mb = 6000, seconds = 600)
lines = split(log, '\n')
errors = filter(l -> occursin(r"^(Verifier error|Error|Warning) #", l), lines)
from_image = any(l -> startswith(l, "build process:") && occursin(r"loaded from: \S+\.ji", l), lines)
# the member and its check's failure named by the build: in a line of the verifier, or in the build's report
named = any(l -> occursin("FW{Int64}", l) && occursin("Grow", l) && occursin(r"ImplementError|fails its check|failed its check", l), lines)
println("faultmember: build ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB; the library from its image: ",
        from_image, "; the member's failure named: ", named)
for l in lines
    (startswith(l, "build process:") || occursin(r"^(Verifier error|Error|Warning) #", l) ||
     startswith(l, "member checks:") || occursin("ImplementError", l)) && println("    ", first(l, 220))
end
from_image || push!(fails, "the build's process did not load the library from its image: the gate tests nothing")
status in (:ok, :failed) || push!(fails, "the build does not end: $status after $(round(dt, digits = 1)) s, peak $peak MB")
if status === :ok && isfile(o)
    # a binary: the member's failure must be reported by the build, and the binary must not print a value outside `Int`
    named || push!(fails, "the build compiled the faulty member without naming its failure")
    exe = joinpath(dir, "faultmember")
    flags = split(read(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`, String))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIBDIR -L$(joinpath(LIBDIR, "julia"))
         -Wl,-rpath,$LIBDIR -Wl,-rpath,$(joinpath(LIBDIR, "julia")) $flags -ljulia-internal`)
    out = read(ignorestatus(`sh -c "$exe a b c 2>&1"`), String)
    println("    binary: ", first(replace(out, '\n' => ' '), 200))
    any(l -> occursin(r"^\s*-?\d+\.\d+\s*$", l), split(out, '\n')) &&
        push!(fails, "the binary printed a value outside the declared `Int`: $(first(strip(out), 80))")
elseif status === :failed
    named || push!(fails, "the build was refused without naming the member and its check's failure")
end
rm(dir; recursive = true, force = true)
isempty(fails) || error("n123_build_checks_members: " * join(fails, "; "))
println("n123_build_checks_members: OK")
