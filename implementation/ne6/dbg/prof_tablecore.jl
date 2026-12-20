# Where TableCore's warm bounds check goes at ne6 (the cost of the stage's predicates): the check once, then the verdict
# cache emptied and the check profiled, ten times over; a flat profile of the engine's own functions.
#     julia --project=env dbg/prof_tablecore.jl <TableCore.jl>
using TraitWorld, Profile, Printf
const B = TraitWorld.Bounds
include(ARGS[1])
M = getglobal(Main, :TableCore)
Base.invokelatest(check_bounds, M)
ts = Float64[]
for i in 1:3
    B.reset!(); push!(ts, @elapsed Base.invokelatest(check_bounds, M))
end
println("warm (no profile): ", join((@sprintf("%.1f", 1000t) for t in ts), ", "), " ms")
Profile.init(n = 10^7, delay = 0.0005)
Profile.@profile for i in 1:10
    B.reset!(); Base.invokelatest(check_bounds, M)
end
Profile.print(IOContext(stdout, :displaysize => (200, 220)); format = :flat, sortedby = :count, mincount = 30, noisefloor = 2)
