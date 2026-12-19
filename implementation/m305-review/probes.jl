# m305 review (E-629): every probe case in a process of its own under a memory and a time limit (../w194/guard.jl),
# with the runtime's trace where the tree has it (JULIA_MEMBER_CHECKS_REPORT=2). One summary per case on stdout; each
# case's output in logs/probe-<label>-<case>.log.
#     julia probes.jl <label> <TraitWorld> case...
include(joinpath(@__DIR__, "..", "w194", "guard.jl"))
const J = joinpath(Sys.BINDIR, Base.julia_exename())
label, lib = ARGS[1], ARGS[2]
for c in ARGS[3:end]
    log = joinpath(@__DIR__, "logs", "probe-$label-$c.log")
    cmd = addenv(`$J --startup-file=no --project=$lib $(joinpath(@__DIR__, "run_case.jl")) $c`, "JULIA_MEMBER_CHECKS_REPORT" => "2")
    status, peak, dt, out = guarded(cmd; rss_mb = 3000, seconds = parse(Int, get(ENV, "PLIMIT", "120")), log)
    ls = split(out, '\n')
    notes = count(l -> startswith(l, "member note: "), ls)
    left = count(l -> startswith(l, "member note: ") && endswith(l, "| left"), ls)
    pick(p) = (i = findfirst(l -> startswith(l, p), ls)) === nothing ? "-" : first(ls[i], 220)
    println("$c: ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB; notes traced ", notes, ", left ", left)
    for p in ("value: ", "raised: ", "answers: ", "member checks: ")
        (s = pick(p)) == "-" || println("    ", s)
    end
    for l in ls
        (startswith(l, "code: ") || startswith(l, "outer at") || startswith(l, "fully typed") ||
         startswith(l, "run of") || startswith(l, "BW ")) && println("    ", first(l, 300))
    end
    flush(stdout)
end
println("probes $label: done")
