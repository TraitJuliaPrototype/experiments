# chk1 (E-958): the statistics port that passes (first-r/) beside the original: ms, best of 15.   SETTING=off one.sh speed.jl <label> [sources]
using TraitWorld, Random, Statistics
Base.with_logger(() -> (include("../arch2/tier.jl"); include(joinpath(@__DIR__, get(ARGS, 1, "first-r"), "stats/trait.jl"))), Base.CoreLogging.NullLogger())
const TS = TraitStatistics; const S = Statistics
best(f) = (f(); minimum(@elapsed(f()) for _ in 1:15) * 1e3)
Random.seed!(1); x = rand(1_000_000); y = rand(1:1000, 1_000_000); g = [i % 2 == 0 ? 1.0 : 2.0 for i in 1:1000]
println("ms, best of 15\toriginal\tthe port\tratio\tthe same value")
for (n, f, h) in (("mean, Float64", () -> S.mean(x), () -> TS.mean(x)), ("var, Float64", () -> S.var(x), () -> TS.var(x)), ("mean, Int", () -> S.mean(y), () -> TS.mean(y)),
                  ("var, Int", () -> S.var(y), () -> TS.var(y)), ("median, Float64", () -> S.median(x), () -> TS.median(x)), ("var, 1000 numbers", () -> S.var(g), () -> TS.var(g)))
    a, b = best(f), best(h); println(n, "\t", round(a, sigdigits = 4), "\t", round(b, sigdigits = 4), "\t", round(b / a, digits = 2), "\t", isapprox(f(), h()))
end
