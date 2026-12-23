# A member of `FloatLike` whose `/` takes its own type only: the first round's `total / count` at it, run (setting off).
using TraitWorld
Base.with_logger(() -> (include("tmp-r1tier.jl"); include("tmp-r1trait.jl")), Base.CoreLogging.NullLogger())
struct Soft <: Real; x::Float64; end
for op in (:+, :-, :*, :/, :max, :min); @eval Base.$op(a::Soft, b::Soft) = Soft($op(a.x, b.x)); end
for op in (:-, :abs, :sqrt, :eps, :typemax, :abs2, :zero, :one); @eval Base.$op(a::Soft) = Soft($op(a.x)); end
for op in (:zero, :one, :eps, :typemax); @eval Base.$op(::Type{Soft}) = Soft($op(Float64)); end
for op in (:<, :<=, :(==), :isless); @eval Base.$op(a::Soft, b::Soft) = $op(a.x, b.x); end
Base.isnan(a::Soft) = isnan(a.x); Base.oftype(::Soft, x::Float64) = Soft(x); Base.oftype(::Soft, x::Int) = Soft(x); Base.hash(a::Soft, h::UInt) = hash(a.x, h)
Base.:^(a::Soft, n::Integer) = Soft(a.x^n); Base.clamp(a::Soft, l::Soft, h::Soft) = Soft(clamp(a.x, l.x, h.x))
t(n, f) = println(n, "\t", try repr(f()) catch e; "RAISES " * first(replace(sprint(showerror, e), r"\s+" => " "), 200) end)
t("a member of FloatLike", () -> Core.eval(Main, :(@implement FloatLike Soft)))
t("and of the port's trait", () -> Core.eval(Main, :(@implement TraitStatistics.Datum{Soft} Soft begin asfloat(x) = x end)))
t("mean(itr) at it", () -> TraitStatistics.mean(Dynamic{Iterable{Soft}}([Soft(1.0), Soft(2.0)])))
t("mean(A) at it", () -> TraitStatistics.mean([Soft(1.0), Soft(2.0)]))
