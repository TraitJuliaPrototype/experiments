# CE9 (chk3): the same, a state of its own that the family's callers do not know
(id = "CE9", way = "the same, a state of its own that the family's callers do not know", finding = "chk3", expect = :refuse,
 package = raw"""
module N_CE9W
using TraitWorld
@enforce_fully_typed @trait_module
export Ring, Shp, Box, area, scaled, twice, unit, loop, total, srt, P1
struct Ring{T}; items::Vector{T}; end
function Base.iterate(b::Ring{T}, i::Int) where {T}
    return i > length(b.items) ? nothing : (b.items[i], i + 1)
end
function Base.iterate(b::Ring{T}) where {T}
    return iterate(b, 1)
end
function Base.eltype(::Type{Ring{T}}) where {T}
    return T
end
function Base.length(b::Ring{T}) where {T}
    return length(b.items)
end
@implement Reiterable{T} Ring{T} where {T}
@implement HasTLength{Int} Ring{T} where {T}
function loop(b::Ring{T})::Int where {T}
    n = 0
    for x in b
        n += 1
    end
    return n
end
@trait Shp begin
    area(x::Shp)::Float64
    scaled(x::Shp, by::Float64)::Float64
    twice(x::Shp)::Float64 = 2.0 * area(x)
    unit(::Type{Self})::Float64
end
struct Box{T}; x::T; end
function area(b::Box{T})::Float64 where {T}
    return 1.0
end
function scaled(b::Box{T}, by::Float64)::Float64 where {T}
    return by
end
function unit(::Type{Box{T}})::Float64 where {T}
    return 1.0
end
@implement Shp Box{T} where {T}
function total(b::Box{T})::Float64 where {T}
    return area(b) + twice(b) + scaled(b, 2.0)
end
function srt(v::Vector{T})::Vector{T} where {T<:Comparable}
    return sort(v)
end
struct P1; a::Int; end
end
module N_CE9
using TraitWorld, ..N_CE9W
@enforce_fully_typed @trait_module
export My, g
struct My; raw::Float64; end
export My
Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, String}} = (b.items[1], "a")
Base.iterate(b::Ring{My}, s::String)::Union{Nothing, Tuple{My, String}} = nothing
g(x::Int)::Int = 1
end
""",
 check = (:holds, raw"""try (iterate(N_CE9W.Ring{N_CE9.My}([N_CE9.My(1.0)]))::Tuple)[2] + 1; true catch; false end"""))
