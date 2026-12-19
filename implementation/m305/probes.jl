# m305 (W-196, E-626): every probe case in a process of its own, under a memory and a time limit (../w194/guard.jl),
# with the runtime's trace (JULIA_MEMBER_CHECKS_REPORT=2), then its oracle (oracle.jl). One line per case and the
# oracle's verdict, on stdout; each case's output in logs/probe-<label>-<case>.log.
#     julia probes.jl <label> <TraitWorld> [cases...]
include(joinpath(@__DIR__, "..", "w194", "guard.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename())
label, lib = ARGS[1], ARGS[2]
cases = length(ARGS) > 2 ? ARGS[3:end] : ["direct", "invoke", "flip", "nest3", "mutual", "mutualflip", "used", "fault", "fault2", "inl_fault2", "inl_ok2"]
nagree = 0
for c in cases
    log = joinpath(@__DIR__, "logs", "probe-$label-$c.log")
    cmd = addenv(`$J --startup-file=no --project=$lib $(joinpath(@__DIR__, "run_case.jl")) $c`, "JULIA_MEMBER_CHECKS_REPORT" => "2")
    status, peak, dt, out = guarded(cmd; rss_mb = 3000, seconds = parse(Int, get(ENV, "PLIMIT", "120")), log)
    println("$c: ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB")
    o = read(`$J --startup-file=no --project=$lib $(joinpath(@__DIR__, "oracle.jl")) $c $log $status`, String)
    for l in split(o, '\n')
        isempty(l) || println("    ", l)
        startswith(l, "AGREE") && (global nagree += 1)
    end
    flush(stdout)
end
println("probes: $nagree of $(length(cases)) cases agree with the rule")
