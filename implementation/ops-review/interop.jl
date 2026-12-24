# interop.jl <first|last> : ambiguities between the library's methods and four number packages', in both load orders, and what a pirate's membership changes for plain code at their types.
lib() = Core.eval(Main, :(using TraitWorld)); PK = (:ForwardDiff, :Unitful, :FixedPointNumbers, :IntervalArithmetic)
ARGS[1] == "first" && lib(); for p in PK; Core.eval(Main, :(import $p)); end; ARGS[1] == "last" && lib()
Core.eval(Main, :(import NumTrait, NumHand)); using Test
module Fam; using TraitWorld
    struct W{V <: AbstractFloat} <: Real; v::V; end
    for g in (:+, :-, :*, :/); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = W($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = $g(a.v, b.v)::Bool; end
    Base.hash(a::W, h::UInt) = hash(a.v, h)
    Base.zero(::Type{W{V}}) where {V <: AbstractFloat} = W(zero(V)); Base.zero(a::W{V}) where {V <: AbstractFloat} = W(zero(V)); Base.one(a::W{V}) where {V <: AbstractFloat} = W(one(V))
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::W{V}) where {V <: AbstractFloat} = W($g(a.v)); end
    Base.isnan(a::W) = isnan(a.v); Base.oftype(::W{V}, x::Int) where {V <: AbstractFloat} = W(V(x)); Base.oftype(::W{V}, x::Float64) where {V <: AbstractFloat} = W(V(x))
    @implement FloatLike W{V} where {V <: AbstractFloat}
end
function amb()
    n = 0; fs = (+, -, *, /, <, <=, max, min, ^, hypot, inv, sign, float, isfinite, isinf, iszero, abs, abs2, eps, typemax, typemin, one, exp, expm1, log, log1p, log10, sin, cos, tanh)
    ours(m) = Base.moduleroot(m.module) in (TraitWorld, NumTrait) || m.module === Fam
    for f in fs; ms = collect(methods(f)); for a in ms; ours(a) || continue; for b in ms
        (ours(b) && objectid(a) > objectid(b)) && continue
        Base.isambiguous(a, b) && (n += 1; n <= 12 && println("  AMBIGUOUS ", a.sig, "  |  ", b.sig, " of ", b.module)); end; end; end
    println("ambiguous pairs with a method of the library's or of a member's: ", n)
end
Base.invokelatest(amb)
const F, U, X, IA = Base.invokelatest(() -> (Main.ForwardDiff, Main.Unitful, Main.FixedPointNumbers, Main.IntervalArithmetic))
show1(v) = string(first(repr(v), 90), "::", nameof(typeof(v)))
ask(f, a...) = try show1(Base.invokelatest(f, a...)) catch e; string("raises ", nameof(typeof(e))) end
un = (-, inv, abs2, sign, float, iszero, isfinite, isinf, abs, hypot); bi = (+, -, *, /, <, <=, max, min, hypot)
function battery(xs)
    d = Dict{String,String}()
    for (i, x) in enumerate(xs)
        for f in un; f === hypot || (d["$f(x$i)"] = ask(f, x)); end
        for (j, y) in enumerate(xs), f in bi; d["$f(x$i, x$j)"] = ask(f, x, y); end
        for n in (0, 1, 3, -2, 300), f in bi; d["$f(x$i, $n)"] = ask(f, x, n); d["$f($n, x$i)"] = ask(f, n, x); end
        for n in (0, 2, 3, -1); d["x$i ^ $n"] = ask(^, x, n); end
        for g in (one, eps, typemax, typemin); d["$g(T)"] = ask(g, typeof(x)); end
    end
    d
end
D(v, p) = Base.invokelatest(F.Dual{Nothing}, v, p)
cases = Any[("ForwardDiff.Dual", :FloatLike, F.Dual{Nothing, Float64, 1}, Any[D(1.0, 2.0), D(-0.0, 1.0), D(0.0, 1.0), D(-3.0, 1.0), D(NaN, 1.0), D(Inf, 1.0)]),
         ("ForwardDiff.Dual, the family", :FloatLike, F.Dual{Nothing, V, 1} where {V <: AbstractFloat}, Any[D(1.0, 2.0), D(-0.0, 1.0), D(0.0, 1.0), D(-3.0, 1.0), D(NaN, 1.0), D(Inf, 1.0)]),
         ("N0f8", :FloatLike, X.N0f8, Any[X.N0f8(0.2), X.N0f8(1.0), X.N0f8(0.0)]), ("N0f8", :Arithmetic, X.N0f8, Any[X.N0f8(0.2), X.N0f8(1.0), X.N0f8(0.0)]), ("N0f8", :Bounded, X.N0f8, Any[X.N0f8(0.2), X.N0f8(1.0)]),
         ("Interval{Float64}", :FloatLike, IA.Interval{Float64}, Any[Base.invokelatest(IA.interval, 1.0, 2.0), Base.invokelatest(IA.interval, -1.0, 1.0)]), ("Interval{Float64}", :Arithmetic, IA.Interval{Float64}, Any[Base.invokelatest(IA.interval, 1.0, 2.0), Base.invokelatest(IA.interval, -1.0, 1.0)]),
         ("Quantity in m", :Additive, typeof(Base.invokelatest(*, 1.0, U.m)), Any[Base.invokelatest(*, v, U.m) for v in (1.0, -2.0, 0.0)]), ("Quantity in m", :FloatLike, typeof(Base.invokelatest(*, 1.0, U.m)), Any[Base.invokelatest(*, v, U.m) for v in (1.0, -2.0, 0.0)])]
for (n, X_, T, xs) in cases
    b = battery(xs); fs = (un..., bi..., ^, one, eps, typemax, typemin); was = Set(m for f in unique(fs) for m in Base.invokelatest(methods, f))
    r = try Core.eval(Main, :(@implement $X_ $T)); "member" catch e; "REFUSED " * replace(first(sprint(showerror, e), 330), "\n" => " ") end
    new = [m for f in unique(fs) for m in Base.invokelatest(methods, f) if !(m in was)]; a = battery(xs); ch = sort([k for k in keys(a) if a[k] != b[k]])
    println("\n", n, " in ", X_, ": ", r, "\n   written ", length(new), ": ", join(unique(string(m.name) for m in new), " "), "\n   plain calls changed ", length(ch), ": ", join(["$k: $(b[k]) -> $(a[k])" for k in first(ch, 7)], "; "))
end
