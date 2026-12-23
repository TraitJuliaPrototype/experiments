# The first round's port (git show 4c5fb1a8:./stats/trait.jl, written to stats/tmp-r1trait.jl), run where the check spoke.
using TraitWorld
Base.with_logger(() -> (include("../tier.jl"); include("tmp-r1trait.jl")), Base.CoreLogging.NullLogger())
const TS = TraitStatistics
t(n, f) = println(n, "\t", try repr(f()) catch e; "RAISES " * first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
b = Base.inferencebarrier(Dynamic{Iterable{Int}}([3, 1, 2]))
t("median(itr) at a box", () -> TS.median(b))
t("var(itr) at a box", () -> TS.var(b))
t("mean(f, A) with a plain function", () -> TS.mean(x -> x + 1, [1, 2]))
struct R1 <: AbstractRange{Int} end
Base.first(::R1) = 1; Base.last(::R1) = 3; Base.length(::R1) = 3
t("var of a range without `step`", () -> TS.var(R1()))
