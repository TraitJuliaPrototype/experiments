# The first round's port (functions handed on, no vector between) beside the last's: what the rewriting for the check costs.   SETTING=off
using TraitWorld, Random
Base.with_logger(() -> (include("tmp-r1tier.jl"); include("tmp-r1trait.jl")), Base.CoreLogging.NullLogger())
const TS = TraitStatistics
best(f) = (f(); minimum(@elapsed(f()) for _ in 1:15) * 1e3)
Random.seed!(1); x = rand(1_000_000)
println("ms, best of 15\ttrait layer, round 1")
for (n, f) in (("mean", () -> TS.mean(x)), ("var", () -> TS.var(x)), ("median", () -> TS.median(x))); println(n, " of 10^6\t", round(best(f), digits = 3)); end
