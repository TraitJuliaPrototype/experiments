# own.jl : a family whose owner wrote its own `max`, `min`, `hypot` (and `<`, `<=` for an integer) before the membership, `where V` as every family's method is. Are they still there after it?
using TraitWorld
TraitWorld.report_pirates!(false)
module Num
    using TraitWorld
    struct W{V <: AbstractFloat} <: Number; v::V; end
    for g in (:+, :-, :*, :/); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = W($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = $g(a.v, b.v)::Bool; end
    Base.hash(a::W, h::UInt) = hash(a.v, h)
    Base.zero(::Type{W{V}}) where {V <: AbstractFloat} = W(zero(V)); Base.zero(a::W{V}) where {V <: AbstractFloat} = W(zero(V)); Base.one(a::W{V}) where {V <: AbstractFloat} = W(one(V))
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::W{V}) where {V <: AbstractFloat} = W($g(a.v)); end
    Base.isnan(a::W) = isnan(a.v); Base.oftype(::W{V}, x::Int) where {V <: AbstractFloat} = W(V(x)); Base.oftype(::W{V}, x::Float64) where {V <: AbstractFloat} = W(V(x))
    # the owner's own
    Base.max(a::W{V}, b::W{V}) where {V <: AbstractFloat} = (println("   the owner's max"); W(max(a.v, b.v)))
    Base.min(a::W{V}, b::W{V}) where {V <: AbstractFloat} = (println("   the owner's min"); W(min(a.v, b.v)))
    Base.hypot(a::W{V}, b::W{V}) where {V <: AbstractFloat} = (println("   the owner's hypot"); W(hypot(a.v, b.v)))
    struct I{V <: Base.BitInteger}; v::V; end          # an integer that orders by its absolute value first, say
    for g in (:+, :-, :*); @eval Base.$g(a::I{V}, b::I{V}) where {V <: Base.BitInteger} = I{V}($g(a.v, b.v)); end
    for g in (:(==), :isequal, :isless); @eval Base.$g(a::I{V}, b::I{V}) where {V <: Base.BitInteger} = $g(a.v, b.v)::Bool; end
    Base.hash(a::I, h::UInt) = hash(a.v, h); Base.Int(a::I) = Int(a.v)
    Base.zero(::Type{I{V}}) where {V <: Base.BitInteger} = I(zero(V)); Base.zero(a::I{V}) where {V <: Base.BitInteger} = I(zero(V)); Base.one(a::I{V}) where {V <: Base.BitInteger} = I(one(V)); Base.oftype(::I{V}, x::Int) where {V <: Base.BitInteger} = I(V(x))
    Base.:<(a::I{V}, b::I{V}) where {V <: Base.BitInteger} = (println("   the owner's <"); a.v < b.v); Base.:<=(a::I{V}, b::I{V}) where {V <: Base.BitInteger} = (println("   the owner's <="); a.v <= b.v)
end
const W, I = Num.W, Num.I
show5(s) = (println(s); for (f, x, y) in ((max, W(1.0), W(2.0)), (min, W(1.0), W(2.0)), (hypot, W(1.0), W(1e-9)), (max, W(-0.0), W(0.0)), (<, I(1), I(2)), (<=, I(1), I(2))); println(f, x, y, " = ", Base.invokelatest(f, x, y), "   by ", Base.invokelatest(which, f, typeof.((x, y))).file, ":", Base.invokelatest(which, f, typeof.((x, y))).line); end)
show5("BEFORE")
Core.eval(Num, :(@implement FloatLike W{V} where {V <: AbstractFloat})); Core.eval(Num, :(@implement IntegerLike I{V} where {V <: Base.BitInteger}))
show5("AFTER")
