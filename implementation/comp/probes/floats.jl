# The vocabulary: the plain packages' original lines, at a trait of the probe's own that states what `FloatLike` leaves out (`Floating`), and at `FloatLike` (g…).
# (`Base.one(::Type{Self})::Self` cannot be written in `@trait`: "no argument typed by Floating or Self, the receiver"; f8 asks without it)
module P
using TraitWorld
@warn_not_fully_typed @trait_module
@trait Floating <: FloatLike begin
    Base.:/(a::Floating, n::Int)::Self
    Base.:*(a::Floating, n::Int)::Self
    Base.:*(n::Int, a::Floating)::Self
    Base.:*(x::Float64, a::Floating)::Self
    Base.:-(n::Int, a::Floating)::Self
    Base.:<(a::Floating, n::Int)::Bool
    Base.:-(a::Floating)::Self
    Base.iszero(a::Floating)::Bool
    Base.inv(a::Floating)::Self
    Base.isfinite(a::Floating)::Bool
    Base.sign(a::Floating)::Self
    Base.hypot(a::Floating, b::Self)::Self
    Base.exp(a::Floating)::Self
end
@implement Floating Float64
f1(total::T, n::Int) where {T<:Floating} = total / n
f2(d::T, n::Int) where {T<:Floating} = (m = zero(T); m += d / n; m)
f3(s::T, n::Int, corrected::Bool) where {T<:Floating} = s / (n - corrected)
f4(v::Vector{T}, h::Float64, i::Int) where {T<:Floating} = v[i] + (h - i) * (v[i+1] - v[i])
f5(t::T, a::T, b::T) where {T<:Floating} = (1 - t) * a + t * b
f6(xs::Vector{Float64}, ys::Vector{T}) where {T<:Floating} = sum((xs[i+1] - xs[i]) * (ys[i] + ys[i+1]) / 2 for i in 1:length(xs)-1)
f7(a::T, b::T) where {T<:Floating} = iszero(a) ? a : (a + b) / 2
f8(a::T) where {T<:Floating} = one(T) - a
f9(a::T) where {T<:Floating} = -a
f10(err::T) where {T<:Floating} = err < 0
f11(v::T, n::Int, e::T) where {T<:Floating} = abs(n * v^(n - 1)) * e
f12(r::T, e::T) where {T<:Floating} = e / 2r
f13(a::T, b::T) where {T<:Floating} = hypot(a, b)
f14(a::T) where {T<:Floating} = exp(a)
f15(a::T, b::T) where {T<:Floating} = sign(a) == sign(b)
f16(x::T, top::T, width::Int) where {T<:Floating} = width * x / top
f17(v::Vector{T}) where {T<:Floating} = zero(eltype(v)) / 1
f18(v::T) where {T<:Floating} = inv(v)
f19(v::T) where {T<:Floating} = 1 - v^2
end
