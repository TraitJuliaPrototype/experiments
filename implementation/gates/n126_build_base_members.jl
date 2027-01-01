# Gate (traits §10.4, §5.10; compiler §7.6, §10.4; open issue 314): a closed build's process checks Base's pattern
# members of `Equatable` as a session does, and they pass. `../w197/prog/hookstate.jl` and a method at `Base.Equatable`
# called at a `Rational` (the program's own use: what Base's code infers on the way is not relied on) as a trimmed build
# (`--trim=safe`, the tree's `juliac-buildscript.jl`), the library's image written first, with the member checks'
# trace (`JULIA_MEMBER_CHECKS_REPORT=2`): the build's process must load the library from its image (else the gate tests
# nothing), the trace must show a member of a family at `Base.Equatable` checked (`Rational{…}`), and the build's report
# must show no failed member check. The build under 6 GB and 600 s (`../w194/guard.jl`).
#     julia --project=<TraitWorld> n126_build_base_members.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const SYS = normpath(joinpath(Sys.BINDIR, "..", "lib", "julia", "sys.so"))
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w197", "prog", "hookstate.jl")
include(joinpath(IMPL, "w194", "guard.jl"))
const PROJ = dirname(Base.active_project())
fails = String[]
dir = mktempdir()
prog = joinpath(dir, "prog.jl")
write(prog, """
include($(repr(PROG)))
eqq(x::Base.Equatable, y::Base.Equatable) = x == y
same(r::Base.RefValue{Rational{Int64}}) = eqq(r[], r[])
Base.Experimental.entrypoint(same, (Base.RefValue{Rational{Int64}},))
""")
env = copy(ENV)
env["JULIA_DEPOT_PATH"] = joinpath(dir, "depot") * ":" * join(DEPOT_PATH, ":")
env["JULIA_PKG_OFFLINE"] = "true"
env["JULIA_MEMBER_CHECKS_REPORT"] = "2"
pc = run(setenv(ignorestatus(`$J -t 1 -J $SYS --startup-file=no --project=$PROJ
                              -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])'`), env))
pc.exitcode == 0 || push!(fails, "the library's image was not written (exit $(pc.exitcode))")
o = joinpath(dir, "hookstate-o.a")
cmd = setenv(`$J -t 1 -J $SYS --startup-file=no --history-file=no --project=$PROJ --output-o $o --output-incremental=no
              --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $prog --output-exe true`, env)
status, peak, dt, log = guarded(cmd; rss_mb = 6000, seconds = 600)
lines = split(log, '\n')
from_image = any(l -> startswith(l, "hookstate: loaded from:") && occursin(r"\.ji\s*$", l), lines)
notes = filter(l -> startswith(l, "member note:") && occursin(r"Rational\{[^}]*\} at Base\.Equatable", l), lines)
report = filter(l -> startswith(l, "member checks:"), lines)
failed = isempty(report) ? nothing : (m = match(r"failed (\d+)", report[end]); m === nothing ? nothing : parse(Int, m.captures[1]))
println("hookstate: build ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB; the library from its image: ",
        from_image, "; Rational members noted at Equatable: ", length(notes))
for l in lines
    (startswith(l, "hookstate: loaded from") || startswith(l, "member checks:") || occursin(r"^(Verifier error|Error) #", l) ||
     (occursin("ImplementError", l) && occursin("Equatable", l))) && println("    ", first(l, 220))
end
from_image || push!(fails, "the build's process did not load the library from its image: the gate tests nothing")
status === :ok || push!(fails, "the build did not end with an output: $status after $(round(dt, digits = 1)) s, peak $peak MB")
isempty(notes) && push!(fails, "no member of a family at Base.Equatable was noted for a check: the gate tests nothing")
failed === nothing && push!(fails, "the build's process reported no member checks")
failed isa Int && failed > 0 && push!(fails, "$failed member checks failed in the build's process: $(report[end])")
rm(dir; recursive = true, force = true)
isempty(fails) || error("n126_build_base_members: " * join(fails, "; "))
println("n126_build_base_members: OK")
