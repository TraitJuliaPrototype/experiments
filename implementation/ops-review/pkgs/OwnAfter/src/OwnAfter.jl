# the owner's own method after the membership
module OwnAfter
    using TraitWorld
    struct W <: Number; v::Float64; end
    for g in (:+, :-, :*, :/); @eval Base.$g(a::W, b::W) = W($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::W, b::W) = $g(a.v, b.v)::Bool; end
    Base.hash(a::W, h::UInt) = hash(a.v, h)
    Base.zero(::Type{W}) = W(zero(Float64)); Base.zero(a::W) = W(zero(Float64)); Base.one(a::W) = W(one(Float64))
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::W) = W($g(a.v)); end
    Base.isnan(a::W) = isnan(a.v); Base.oftype(::W, x::Int) = W(Float64(x)); Base.oftype(::W, x::Float64) = W(Float64(x))
    @implement FloatLike W
    Base.hypot(a::W, b::W) = W(hypot(a.v, b.v))
end
