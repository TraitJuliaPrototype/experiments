"A later package: a number of its own that the other packages' code runs on, a collection of its own, and a method for a function of TextTables."
module LateMember

using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables
using TraitWorld
@warn_not_fully_typed @trait_module
export Fixed, Bag, use

"A number with four decimals, kept as an integer."
struct Fixed <: Real
    raw::Int
end
fixed(x::Float64) = Fixed(round(Int, x * 10000))
float64(a::Fixed) = a.raw / 10000
Base.convert(::Type{Fixed}, x::Float64) = fixed(x)
Base.convert(::Type{Fixed}, x::Int) = Fixed(x * 10000)
Base.promote_rule(::Type{Fixed}, ::Type{Int}) = Fixed
Base.promote_rule(::Type{Fixed}, ::Type{Float64}) = Fixed
Base.:+(a::Fixed, b::Fixed) = Fixed(a.raw + b.raw)
Base.:-(a::Fixed, b::Fixed) = Fixed(a.raw - b.raw)
Base.:-(a::Fixed) = Fixed(-a.raw)
Base.:*(a::Fixed, b::Fixed) = Fixed(div(a.raw * b.raw, 10000))
Base.:/(a::Fixed, b::Fixed) = Fixed(div(a.raw * 10000, b.raw))
Base.:<(a::Fixed, b::Fixed) = a.raw < b.raw
Base.:<=(a::Fixed, b::Fixed) = a.raw <= b.raw
Base.isless(a::Fixed, b::Fixed) = isless(a.raw, b.raw)
Base.:(==)(a::Fixed, b::Fixed) = a.raw == b.raw
Base.isequal(a::Fixed, b::Fixed) = a.raw == b.raw
Base.hash(a::Fixed, h::UInt) = hash(a.raw, h)
Base.zero(::Type{Fixed}) = Fixed(0)
Base.one(::Type{Fixed}) = Fixed(10000)
Base.abs(a::Fixed) = Fixed(abs(a.raw))
Base.isnan(a::Fixed) = false
Base.sqrt(a::Fixed) = fixed(sqrt(float64(a)))
Base.eps(a::Fixed) = Fixed(1)
Base.typemax(::Type{Fixed}) = Fixed(typemax(Int))
Base.show(io::IO, a::Fixed) = print(io, float64(a), "f")

"Items in no order."
struct Bag{T}
    items::Vector{T}
end
Base.iterate(b::Bag, i::Int = 1) = i > length(b.items) ? nothing : (b.items[i], i + 1)
Base.length(b::Bag) = length(b.items)
Base.eltype(::Type{Bag{T}}) where {T} = T

@implement FloatLike Fixed
@implement Reiterable{T} Bag{T} where {T}
@implement HasTLength{Int} Bag{T} where {T}

TextTables.cell(x::Fixed, digits::Int) = string(float64(x))

function use()
    v = [fixed(1.5), fixed(2.5), fixed(4.0)]
    t = table(v)
    fit = linefit([0.0, 1.0, 2.0], v)
    m = SortedMap([x => string(x) for x in v])
    return string(mean(v), " ", std(v), " ", median(Bag(v)), " ", fit.slope, " ", length(RingBuffer(Bag(v))), " ", first(m)[1], "\n", t)
end

if ccall(:jl_generating_output, Cint, ()) == 1
    use()
end

end
