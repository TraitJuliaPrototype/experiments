# ../../user/heap2.jl as a package
module A
using TraitWorld
@enforce_fully_typed @trait_module
# a container: a binary heap with a priority, in the style of Rust's BinaryHeap<T: Ord> and Swift's Heap<Element: Comparable>
export Heap, enqueue!, dequeue!, top, drain!, merge_heaps, heap, topk
struct Heap{T<:Comparable}
    items::Vector{T}
end
function heap(::Type{T})::Heap{T} where {T<:Comparable}
    return Heap{T}(T[])
end
function heap(xs::Vector{T})::Heap{T} where {T<:Comparable}
    h = Heap{T}(copy(xs))
    for i in div(length(xs), 2):-1:1
        sift_down!(h, i)
    end
    return h
end
function sift_up!(h::Heap{T}, i::Int)::Nothing where {T<:Comparable}
    x = h.items[i]
    while i > 1
        p = i >> 1
        isless(x, h.items[p]) || break
        h.items[i] = h.items[p]
        i = p
    end
    h.items[i] = x
    return nothing
end
function sift_down!(h::Heap{T}, i::Int)::Nothing where {T<:Comparable}
    n = length(h.items)
    while 2i <= n
        c = 2i
        if c < n && isless(h.items[c+1], h.items[c])
            c += 1
        end
        isless(h.items[c], h.items[i]) || return nothing
        h.items[i], h.items[c] = h.items[c], h.items[i]
        i = c
    end
    return nothing
end
function enqueue!(h::Heap{T}, x::T)::Heap{T} where {T<:Comparable}
    push!(h.items, x)
    sift_up!(h, length(h.items))
    return h
end
function top(h::Heap{T})::Union{Nothing,T} where {T<:Comparable}
    return isempty(h.items) ? nothing : first(h.items)
end
function dequeue!(h::Heap{T})::Union{Nothing,T} where {T<:Comparable}
    isempty(h.items) && return nothing
    x = h.items[1]
    y = pop!(h.items)
    if !isempty(h.items)
        h.items[1] = y
        sift_down!(h, 1)
    end
    return x
end
Base.length(h::Heap)::Int = length(h.items)
Base.isempty(h::Heap)::Bool = isempty(h.items)
Base.eltype(::Type{Heap{T}}) where {T<:Comparable} = T
function Base.iterate(h::Heap{T}, i::Int = 1)::Union{Nothing,Tuple{T,Int}} where {T<:Comparable}
    return i > length(h.items) ? nothing : (h.items[i], i + 1)
end
function drain!(h::Heap{T})::Vector{T} where {T<:Comparable}
    out = T[]
    while true
        x = dequeue!(h)
        x === nothing && return out
        push!(out, x)
    end
end
function merge_heaps(a::Heap{T}, b::Heap{T})::Heap{T} where {T<:Comparable}
    return heap(vcat(a.items, b.items))
end
function topk(xs::Vector{T}, k::Int)::Vector{T} where {T<:Comparable}
    h = heap(xs)
    return T[something(dequeue!(h)) for _ in 1:min(k, length(xs))]
end
function Base.show(io::IO, h::Heap{T})::Nothing where {T<:Comparable}
    print(io, "Heap(", length(h), " items, least ", top(h), ")")
    return nothing
end

end
