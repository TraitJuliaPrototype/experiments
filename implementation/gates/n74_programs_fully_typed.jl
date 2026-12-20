# Gate (open issue 268; compiler §2.7, §7.6; traits §16): each demonstrator's program passes the build's check in a
# session. `fully_typed` at the program's `main` applies the closed build's rules and lists what a trimmed build
# would refuse; it agrees with the build's verifier (open issue 268, E-565) in about a minute a program, where the
# build takes minutes. So a change that breaks a program's build is caught at its commit, not at the next round of
# builds (`w159/rows/g6_builds.sh`). The programs: the table's, the plot's, the report's (w135/apps), the ODE program
# (w135/apps/ode.jl) and the ODE program with callbacks it knows (w158/port/apps/ode_cb.jl).
# One process per program, in W-134's demo environment (w134/env_demo), its library replaced by the tree this gate
# runs with. PROGRAMS="ode ode_cb" chooses some.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n74_programs_fully_typed.jl
using Test
const U = normpath(joinpath(@__DIR__, ".."))
const WS = normpath(joinpath(U, "..", ".."))   # where the environment's relative paths lead from here
const R = normpath(get(ENV, "TW_ROOT", WS))   # the workspace: TW_ROOT (tools/oracles/oracles.sh sets it), else from this path
const APPS = Dict("table" => "w135/apps/table.jl", "plot" => "w135/apps/plot.jl", "report" => "w135/apps/report.jl",
                  "ode" => "w135/apps/ode.jl", "ode_cb" => "w158/port/apps/ode_cb.jl")
const PROGRAMS = split(get(ENV, "PROGRAMS", "table plot report ode ode_cb"))
# the demo environment with this gate's library (its project's tree) in place of the workspace's TraitWorld
lib = dirname(Base.active_project())
env = mktempdir()
run(`python3 $(joinpath(U, "w159", "mkenv.py")) $(joinpath(U, "w134", "env_demo")) $env $WS=$R $(joinpath(WS, "TraitWorld"))=$lib`)
const CHECK = """
include(ARGS[1])
r = TraitWorld.fully_typed(Main.main, (Vector{String},))
println("refusals ", length(r.refusals))
for x in r.refusals; println("REFUSAL ", first(replace(x, "\\n" => " "), 300)); end
exit(TraitWorld.isfullytyped(r) && isempty(r.refusals) ? 0 : 1)
"""
failed = String[]
for p in PROGRAMS
    t0 = time()
    cmd = addenv(`$(Base.julia_cmd()) --startup-file=no --project=$env -e $CHECK $(joinpath(U, APPS[p]))`,
                 "VERIFY" => "0", "TABLE_PLAIN" => "0", "REPORT_PLAIN" => "0", "ODE_PLAIN" => "0")
    out = IOBuffer()
    ok = success(pipeline(ignorestatus(cmd); stdout = out, stderr = out))
    s = String(take!(out))
    println(p, ": ", ok ? "0 refusals" : "REFUSED", " (", round(time() - t0; digits = 1), " s)")
    ok || (println(join(last(split(s, '\n'), 12), '\n')); push!(failed, p))
end
@test isempty(failed)
println("n74_programs_fully_typed: OK")
