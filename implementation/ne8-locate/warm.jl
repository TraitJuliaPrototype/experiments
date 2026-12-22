# E-734: ODECore's check in a session, its engine's code compiled by a check before, the check's code and verdicts emptied
# (`reset!`): sampled over ten checks, 3 ms (bounds.jl's profile knob). Julia's lookups and results kept across worlds
# (LOOKUPS, JRT, SPLITS) stay (warm), then emptied (`cold tables`: what a package's first check pays, no compile).
#     julia --project=env warm.jl <out prefix>
using TraitWorld, ODECore
const B = TraitWorld.Bounds
ms = TraitWorld.package_entries(ODECore)
check_bounds(ODECore; ms)
for (lab, clear) in (("warm", false), ("coldtables", true))
    prep() = (B.reset!(); clear && (empty!(B.LOOKUPS); empty!(B.JRT); empty!(B.SPLITS); empty!(B.RAISE)); GC.gc())
    prep(); check_bounds(ODECore; ms)
    ts = Float64[]
    for _ in 1:3; prep(); push!(ts, @elapsed check_bounds(ODECore; ms)); end
    for i in 1:8
        prep()
        i == 1 ? B.profile_start() : ccall(:jl_profile_start_timer, Cint, (UInt8,), 0)
        check_bounds(ODECore; ms)
        i == 8 || ccall(:jl_profile_stop_timer, Cvoid, ())
    end
    B.profile_dump(string(ARGS[1], "-", lab, ".samples"))
    println(lab, ": the check unprofiled ", round.(ts; digits = 3), " s")
end
exit(0)
