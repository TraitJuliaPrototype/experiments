# One small loop: the original, the port through its plain layer, the port called directly.     SETTING=off julia speed.jl
using TraitWorld, Random
import Statistics; const O = Statistics
Base.with_logger(() -> (include("../tier.jl"); include("trait.jl"); eval(:(module New; using ..TraitWorld; import ..TraitDatum, ..TraitStatistics; const __dummy = 1; end)); Core.eval(New, :(include($(joinpath(@__DIR__, "plain.jl")))))), Base.CoreLogging.NullLogger())
const D = New.Statistics; const TS = TraitStatistics
best(f) = (f(); minimum(@elapsed(f()) for _ in 1:15) * 1e3)
Random.seed!(1); x = rand(1_000_000); t = Dynamic{Iterable{Float64}}(x); r = 1:1_000_000
p(a...) = println(join(a, "\t"))
p("ms, best of 15", "original", "plain layer", "trait layer", "at the box, or compiled_for")
p("mean of 10^6", (round(best(f), digits = 3) for f in (() -> O.mean(x), () -> D.mean(x), () -> TS.mean(x), () -> TS.mean(t)))...)
p("var of 10^6", (round(best(f), digits = 3) for f in (() -> O.var(x), () -> D.var(x), () -> TS.var(x), () -> TS.var(t)))...)
p("median of 10^6", (round(best(f), digits = 3) for f in (() -> O.median(x), () -> D.median(x), () -> TS.median(x), () -> TS.median(compiled_for(x))))...)
p("bytes of mean", @allocated(O.mean(x)), @allocated(D.mean(x)), @allocated(TS.mean(x)))
