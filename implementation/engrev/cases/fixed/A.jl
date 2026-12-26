# ../../user/fixed2.jl as a package
module A
using TraitWorld
@enforce_fully_typed @trait_module
# a numeric type: decimal fixed point, and an interval over any ordered number, in the style of Rust's num-traits
export Fixed, Interval, hull, width, midpoint, total, mean_, polyval, dot_
struct Fixed <: Real
    raw::Int
end
const ONE_ = 10_000
Fixed(x::Float64)::Fixed = Fixed(round(Int, x * ONE_))
Base.:(+)(a::Fixed, b::Fixed)::Fixed = Fixed(a.raw + b.raw)
Base.:(-)(a::Fixed, b::Fixed)::Fixed = Fixed(a.raw - b.raw)
Base.:(-)(a::Fixed)::Fixed = Fixed(-a.raw)
Base.:(*)(a::Fixed, b::Fixed)::Fixed = Fixed(div(a.raw * b.raw, ONE_))
Base.:(/)(a::Fixed, b::Fixed)::Fixed = Fixed(div(a.raw * ONE_, b.raw))
Base.:(==)(a::Fixed, b::Fixed)::Bool = a.raw == b.raw
Base.:(<)(a::Fixed, b::Fixed)::Bool = a.raw < b.raw
Base.isless(a::Fixed, b::Fixed)::Bool = a.raw < b.raw
Base.hash(a::Fixed, h::UInt)::UInt = hash(a.raw, h)
Base.zero(::Type{Fixed})::Fixed = Fixed(0)
Base.one(::Type{Fixed})::Fixed = Fixed(ONE_)
Base.convert(::Type{Fixed}, n::Int)::Fixed = Fixed(n * ONE_)
Base.convert(::Type{Fixed}, x::Float64)::Fixed = Fixed(x)
Base.convert(::Type{Fixed}, x::Fixed)::Fixed = x
Base.Float64(a::Fixed)::Float64 = a.raw / ONE_
Base.promote_rule(::Type{Fixed}, ::Type{Int}) = Fixed
Base.show(io::IO, a::Fixed)::Nothing = print(io, Float64(a))
@implement Comparable Fixed
@implement Arithmetic Fixed
struct Interval{T<:Comparable}
    lo::T
    hi::T
    function Interval{T}(a::T, b::T) where {T<:Comparable}
        return isless(a, b) ? new{T}(a, b) : new{T}(b, a)
    end
end
function hull(a::Interval{T}, b::Interval{T})::Interval{T} where {T<:Comparable}
    return Interval{T}(isless(a.lo, b.lo) ? a.lo : b.lo, isless(a.hi, b.hi) ? b.hi : a.hi)
end
Base.in(x::T, a::Interval{T}) where {T<:Comparable} = !isless(x, a.lo) && !isless(a.hi, x)
function hull(xs::Vector{T})::Interval{T} where {T<:Comparable}
    return Interval{T}(minimum(xs)::T, maximum(xs)::T)
end
function Base.:(+)(a::Interval{T}, b::Interval{T})::Interval{T} where {T<:FloatLike}
    return Interval{T}(a.lo + b.lo, a.hi + b.hi)
end
function width(a::Interval{T})::T where {T<:FloatLike}
    return a.hi - a.lo
end
function midpoint(a::Interval{T})::T where {T<:FloatLike}
    return (a.lo + a.hi) / 2
end
function total(xs::Vector{T})::T where {T<:Arithmetic}
    s = zero(T)
    for x in xs
        s += x
    end
    return s
end
function mean_(xs::Vector{T})::T where {T<:FloatLike}
    return sum(xs) / length(xs)
end
function polyval(cs::Vector{T}, x::T)::T where {T<:Arithmetic}
    y = zero(T)
    for c in Iterators.reverse(cs)
        y = y * x + c
    end
    return y
end
function dot_(xs::Vector{T}, ys::Vector{T})::T where {T<:Arithmetic}
    length(xs) == length(ys) || throw(DimensionMismatch("lengths $(length(xs)) and $(length(ys))"))
    s = zero(T)
    for (x, y) in zip(xs, ys)
        s += x * y
    end
    return s
end

end
