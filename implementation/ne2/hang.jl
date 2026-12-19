# Open issue 318's hang: the bounds check of one of ODECore's entries under a time limit, with a profile of where the
# time goes and the engine's trace (FTA2_TRACE=1). A watchdog on the interactive thread prints the profile and ends
# the process at the limit.
#     julia --threads=1,1 --project=env hang.jl <seconds> [method name] [nargs] [all]
using TraitWorld, Profile
const B = TraitWorld.Bounds
@eval using ODECore
const LIMIT = parse(Float64, ARGS[1])
name = length(ARGS) >= 2 ? Symbol(ARGS[2]) : :SolverOptions
nargs = length(ARGS) >= 3 ? parse(Int, ARGS[3]) : 5
entries = TraitWorld.package_entries(ODECore)
pick = [m for m in entries if m.name === name && m.nargs - 1 == nargs]
println("entries ", length(entries), "; picked ", pick)
ms = "all" in ARGS ? entries : pick
Profile.init(n = 10^7, delay = 0.002)
function report(why)
    Profile.stop_timer()
    println("=== profile (", why, ")")
    Profile.print(IOContext(stdout, :displaysize => (300, 250)); format = :flat, sortedby = :count, mincount = 30, noisefloor = 2)
    println("=== tree")
    Profile.print(IOContext(stdout, :displaysize => (300, 250)); maxdepth = 80, mincount = 200, noisefloor = 2)
    println("=== trace counts ", B.TRACE_N)
    flush(stdout); flush(stderr)
end
Threads.@spawn :interactive begin
    sleep(LIMIT)
    report("the limit, $(LIMIT) s")
    ccall(:_exit, Cvoid, (Cint,), 3)
end
t = @elapsed (r = Profile.@profile Base.invokelatest(check_bounds, ODECore; ms))
println("ended in ", round(t; digits = 1), " s")
for v in r.verdicts
    println(v.method.name, " ", v.verdict, " ", length(v.faults), " faults")
    for f in v.faults[1:min(end, 5)]; println("    ", f.kind, ": ", first(string(f.what), 200)); end
end
report("ended")
