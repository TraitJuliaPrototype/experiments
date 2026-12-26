"""
A vector of a fixed capacity that forgets its oldest item when a new one finds no room.
"""
module RingBuffers

using TraitWorld
@enforce_fully_typed @trait_module

export RingBuffer, capacity, rolling

mutable struct RingBuffer{T} <: AbstractVector{T}
    const data::Vector{T}
    start::Int                  # where the oldest item is
    len::Int
    function RingBuffer{T}(capacity::Int) where {T}
        capacity > 0 || throw(ArgumentError("a ring buffer needs a capacity of 1 or more, not $capacity"))
        return new{T}(Vector{T}(undef, capacity), 1, 0)
    end
end
"""
    RingBuffer(items; capacity = length(items))

The last `capacity` of `items`.
"""
function RingBuffer(items::All{Iterable{T},HasTLength{Int}}; capacity::Int = max(length(items), 1)) where {T}
    return append!(RingBuffer{T}(capacity), items)
end

capacity(rb::RingBuffer)::Int = length(rb.data)
Base.isfull(rb::RingBuffer) = rb.len == capacity(rb)
position(rb::RingBuffer, i::Int) = mod1(rb.start + i - 1, capacity(rb))

# an item as it is stored
item(::RingBuffer{T}, x) where {T} = @assume convert(T, x)::T

Base.size(rb::RingBuffer) = (rb.len,)
Base.IndexStyle(::Type{<:RingBuffer}) = IndexLinear()
function Base.getindex(rb::RingBuffer, i::Int)
    @boundscheck checkbounds(rb, i)
    return rb.data[position(rb, i)]
end
function Base.setindex!(rb::RingBuffer, x, i::Int)
    @boundscheck checkbounds(rb, i)
    rb.data[position(rb, i)] = item(rb, x)
    return rb
end

@implement MutableIndexable{T} RingBuffer{T} where {T}

"Add `x` as the newest item; the oldest is forgotten when the buffer is full."
function Base.push!(rb::RingBuffer, x)
    if isfull(rb)
        rb.data[rb.start] = item(rb, x)
        rb.start = position(rb, 2)
    else
        rb.len += 1
        rb.data[position(rb, rb.len)] = item(rb, x)
    end
    return rb
end
function Base.pushfirst!(rb::RingBuffer, x)
    isfull(rb) && pop!(rb)
    rb.start = mod1(rb.start - 1, capacity(rb))
    rb.len += 1
    rb.data[rb.start] = item(rb, x)
    return rb
end
function Base.append!(rb::RingBuffer, items::Iterable{S}) where {S}
    for x in items
        push!(rb, x)
    end
    return rb
end
function Base.pop!(rb::RingBuffer)
    isempty(rb) && throw(ArgumentError("the buffer is empty"))
    x = rb[end]
    rb.len -= 1
    return x
end
function Base.popfirst!(rb::RingBuffer)
    isempty(rb) && throw(ArgumentError("the buffer is empty"))
    x = rb[1]
    rb.start = position(rb, 2)
    rb.len -= 1
    return x
end
function Base.empty!(rb::RingBuffer)
    rb.start = 1
    rb.len = 0
    return rb
end

function Base.copy(rb::RingBuffer{T}) where {T}
    out = RingBuffer{T}(capacity(rb))
    return append!(out, rb)
end

"Call `f` on every item, the oldest first, without the cost of an index per item."
function Base.foreach(f::Callable{Tuple{T},Any}, rb::RingBuffer{T}) where {T}
    n = min(rb.len, capacity(rb) - rb.start + 1)
    for i in rb.start:rb.start+n-1
        f(rb.data[i])
    end
    for i in 1:rb.len-n
        f(rb.data[i])
    end
end

@declare rolling(f::Callable{Tuple{RingBuffer{T}},R}, items::Iterable{T}, n::Int; partial::Bool)::Vector where {T,R}

"""
    rolling(f, items, n; partial = false)

`f` of each window of `n` items, as a vector. With `partial`, also of the first windows, which are shorter.
"""
function rolling(f::Callable{Tuple{RingBuffer{T}},R}, items::Iterable{T}, n::Int; partial::Bool = false) where {T,R}
    window = RingBuffer{T}(n)
    return [f(window) for x in items if (push!(window, x); partial || isfull(window))]
end

function Base.show(io::IO, rb::RingBuffer)
    print(io, "RingBuffer(")
    @assume join(io, rb, ", ")::Nothing
    print(io, "; capacity = ", capacity(rb), ")")
end
function Base.show(io::IO, ::MIME"text/plain", rb::RingBuffer)
    print(io, rb.len, " of ", capacity(rb), " items")
    for (i, x) in enumerate(rb)
        print(io, "\n ", lpad(i, ndigits(rb.len)), ": ", x)
    end
end

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    let rb = RingBuffer([1.0, 2.0, 3.0]; capacity = 2)
        push!(rb, 4.0); pop!(rb); string(rb); sprint(show, MIME"text/plain"(), rb); rolling(sum, [1.0, 2.0, 3.0], 2)
    end
end

end
