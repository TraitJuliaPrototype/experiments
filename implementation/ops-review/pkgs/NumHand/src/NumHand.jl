# the same, with the operations of the list written by hand, plain
module NumHand
    struct W <: Number; v::Float64; end
    for g in (:+, :-, :*, :/); @eval Base.$g(a::W, b::W) = W($g(a.v, b.v)); end
    for g in (:(==), :isequal, :<, :<=, :isless); @eval Base.$g(a::W, b::W) = $g(a.v, b.v)::Bool; end
    Base.hash(a::W, h::UInt) = hash(a.v, h)
    Base.zero(::Type{W}) = W(zero(Float64)); Base.zero(a::W) = W(zero(Float64)); Base.one(a::W) = W(one(Float64))
    for g in (:abs, :sqrt, :eps, :typemax); @eval Base.$g(a::W) = W($g(a.v)); end
    Base.isnan(a::W) = isnan(a.v); Base.oftype(::W, x::Int) = W(Float64(x)); Base.oftype(::W, x::Float64) = W(Float64(x))
    # what `@implement` writes at such a number, by hand
    for g in (:+, :-, :*, :/); @eval (Base.$g(a::W, n::Int) = $g(a, oftype(a, n)); Base.$g(n::Int, a::W) = $g(oftype(a, n), a)); end
    for g in (:<, :<=); @eval (Base.$g(a::W, n::Int) = $g(a, oftype(a, n)); Base.$g(n::Int, a::W) = $g(oftype(a, n), a)); end
    Base.:-(a::W) = W(-a.v); Base.one(::Type{W}) = W(1.0); Base.eps(::Type{W}) = W(eps(1.0)); Base.typemax(::Type{W}) = W(Inf); Base.isinf(a::W) = isinf(a.v); Base.isfinite(a::W) = isfinite(a.v); Base.inv(a::W) = W(inv(a.v)); Base.float(a::W) = a; Base.sign(a::W) = W(sign(a.v)); Base.iszero(a::W) = iszero(a.v)
    for g in (:max, :min); @eval (Base.$g(a::W, b::W) = W($g(a.v, b.v)); Base.$g(a::W, n::Int) = $g(a, oftype(a, n))); end
    Base.abs2(a::W) = W(abs2(a.v)); Base.hypot(a::W, b::W) = W(hypot(a.v, b.v)); Base.:^(a::W, n::Int) = W(a.v ^ n)
end
