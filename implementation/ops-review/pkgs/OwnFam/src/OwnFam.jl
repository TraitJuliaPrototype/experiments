# a family whose owner wrote its own `max` before the membership
module OwnFam
    using TraitWorld
    struct W{V <: AbstractFloat} <: Number; v::V; end
    for g in (:+, :-, :*, :/); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = W($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::W{V}, b::W{V}) where {V <: AbstractFloat} = $g(a.v, b.v)::Bool; end
    Base.hash(a::W, h::UInt) = hash(a.v, h)
    Base.zero(::Type{W{V}}) where {V <: AbstractFloat} = W(zero(V)); Base.zero(a::W{V}) where {V <: AbstractFloat} = W(zero(V)); Base.one(a::W{V}) where {V <: AbstractFloat} = W(one(V))
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::W{V}) where {V <: AbstractFloat} = W($g(a.v)); end
    Base.isnan(a::W) = isnan(a.v); Base.oftype(::W{V}, x::Int) where {V <: AbstractFloat} = W(V(x)); Base.oftype(::W{V}, x::Float64) where {V <: AbstractFloat} = W(V(x))
    Base.max(a::W{V}, b::W{V}) where {V <: AbstractFloat} = W(max(a.v, b.v))
    @implement FloatLike W{V} where {V <: AbstractFloat}
end
