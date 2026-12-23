# E-944: the trait layer of DataStructures' accumulator and binary heap (rule 20's `TraitPkg`)
module TraitCounters
using TraitWorld
@warn_not_fully_typed @trait_module surface = Main.Tier
export Accumulator, counter, inc!, dec!, reset!, nlargest, Count, MultiplicityException

"A count: added and ordered. (`All{Arithmetic, Comparable}` as a variable's bound is read at its box, where `a - b` has no method.)"
@trait Count <: (Arithmetic, Comparable) begin end
@implement Count IntegerLike
@implement Count FloatLike

"Totals per key: `V` can be added; the comparisons ask for an order of it."
struct Accumulator{K, V <: Arithmetic} <: AbstractDict{K, V}
    map::Dict{K, V}
end
function Accumulator{K, V}() where {K, V <: Arithmetic}
    return Accumulator{K, V}(Dict{K, V}())
end

@declare counter(seq::Iterable{K})::Accumulator{K, Int} where {K}
function counter(seq::Iterable{K}) where {K}
    ct = Accumulator{K, Int}()
    for x in seq
        inc!(ct, x)
    end
    return ct
end

function Base.copy(ct::Accumulator{K, V}) where {K, V <: Arithmetic}
    return Accumulator{K, V}(copy(ct.map))
end
Base.length(a::Accumulator)::Int = length(a.map)

## retrieval
function Base.get(ct::Accumulator{K, V}, x::K, default::D)::Union{V, D} where {K, V <: Arithmetic, D}
    return get(ct.map, x, default)
end
function Base.getindex(ct::Accumulator{K, V}, x::K)::V where {K, V <: Arithmetic}
    return get(ct.map, x, zero(V))
end
function Base.setindex!(ct::Accumulator{K, V}, v::V, x::K) where {K, V <: Arithmetic}
    ct.map[x] = v
    return ct
end
function Base.haskey(ct::Accumulator{K, V}, x::K)::Bool where {K, V <: Arithmetic}
    return haskey(ct.map, x)
end

## iteration
function Base.iterate(ct::Accumulator{K, V})::Union{Nothing, Tuple{Pair{K, V}, Int}} where {K, V <: Arithmetic}
    return iterate(ct.map)
end
function Base.iterate(ct::Accumulator{K, V}, s::Int)::Union{Nothing, Tuple{Pair{K, V}, Int}} where {K, V <: Arithmetic}
    return iterate(ct.map, s)
end

# manipulation
function inc!(ct::Accumulator{K, V}, x::K, v::V)::V where {K, V <: Arithmetic}
    return ct[x] += v
end
function inc!(ct::Accumulator{K, V}, x::K)::V where {K, V <: Arithmetic}
    return inc!(ct, x, one(zero(V)))
end
function dec!(ct::Accumulator{K, V}, x::K, v::V)::V where {K, V <: Arithmetic}
    return ct[x] -= v
end

function Base.merge!(ct::Accumulator{K, V}, other::Accumulator{K, V}) where {K, V <: Arithmetic}
    for p in other.map
        x, v = p.first, p.second
        inc!(ct, x, v)
    end
    return ct
end

function reset!(ct::Accumulator{K, V}, x::K)::V where {K, V <: Arithmetic}
    return haskey(ct.map, x) ? pop!(ct.map, x) : zero(V)
end

"The `n` most common keys with their counts, the most common first."
function nlargest(acc::Accumulator{K, V}, n::Int)::Vector{Pair{K, V}} where {K, V <: Count}
    # (insertion into the first `n`: `sort!` cannot be given a function of this module)
    0 <= n <= length(acc.map) || throw(BoundsError())
    top = Pair{K, V}[]
    for p in acc.map
        i = length(top)
        i < n ? push!(top, p) : (i > 0 && isless(last(top[i]), last(p))) ? (i -= 1) : continue
        while i >= 1 && isless(last(top[i]), last(p))
            top[i + 1] = top[i]
            i -= 1
        end
        top[i + 1] = p
    end
    return top
end

## Multiset operations
struct MultiplicityException{K, V} <: Exception
    k::K
    v::V
end
function Base.showerror(io::IO, err::MultiplicityException)::Nothing
    print(io, "When using an `Accumulator` as a multiset, all elements must have positive multiplicity")
    print(io, " element `$(err.k)` has multiplicity $(err.v)")
end

ispositive(v::V) where {V <: Count} = isless(zero(V), v)
isnegative(v::V) where {V <: Count} = isless(v, zero(V))
drop_nonpositive!(a::Accumulator, k) = (ispositive(a[k]) || delete!(a.map, k); nothing)

function Base.setdiff(a::Accumulator{K, V}, b::Accumulator{K, V}) where {K, V <: Count}
    ret = Accumulator{K, V}(copy(a.map))
    for p in b.map
        k, v = p.first, p.second
        ispositive(v) || throw(MultiplicityException(k, v))
        dec!(ret, k, v)
        drop_nonpositive!(ret, k)
    end
    return ret
end

function Base.issubset(a::Accumulator{K, V}, b::Accumulator{K, V})::Bool where {K, V <: Count}
    for p in a.map
        k, v = p.first, p.second
        isless(b[k], v) && return false
    end
    return true
end

function Base.union!(a::Accumulator{K, V}, b::Accumulator{K, V}) where {K, V <: Count}
    for p in b.map
        kb, vb = p.first, p.second
        va = a[kb]
        isnegative(vb) && throw(MultiplicityException(kb, vb))
        isnegative(va) && throw(MultiplicityException(kb, va))
        a[kb] = isless(va, vb) ? vb : va
    end
    return a
end

function Base.intersect!(a::Accumulator{K, V}, b::Accumulator{K, V}) where {K, V <: Count}
    # both multiplicities are checked, so the keys of each are visited; `a` is changed only after its keys are read
    for p in b.map
        k, vb = p.first, p.second
        isnegative(vb) && throw(MultiplicityException(k, vb))
    end
    for p in collect(a.map)
        k, va = p.first, p.second
        isnegative(va) && throw(MultiplicityException(k, va))
        vb = b[k]
        a[k] = isless(vb, va) ? vb : va
        drop_nonpositive!(a, k) # Drop any that ended up zero
    end
    return a
end

function Base.show(io::IO, acc::Accumulator{K, V})::Nothing where {K, V <: Arithmetic}
    l = length(acc)
    if l > 0
        print(io, "Accumulator(")
    else
        print(io, "Accumulator{$K,$V}(")
    end
    first = true
    for p in acc.map
        k, v = p.first, p.second
        first || print(io, ", ")
        first = false
        print(io, k, " => ", v)
    end
    print(io, ")")
end
end

module TraitHeaps
using TraitWorld
@warn_not_fully_typed @trait_module surface = Main.Tier
export Heap, heapify!, heappush!, heappop!, isheap, nextreme

# The order is a function `less(a, b)`: any element type has a heap, given an order of it.

# Binary heap indexing
heapleft(i::Int) = 2i
heapright(i::Int) = 2i + 1
heapparent(i::Int) = div(i, 2)

# `less`, or its reverse (a flag: no `Callable` parameter takes a closure of this module)
before(less::Callable{Tuple{T, T}, Bool}, rev::Bool, a::T, b::T) where {T} = rev ? less(b, a) : less(a, b)

# Binary min-heap percolate down.
function percolate_down!(xs::MutableIndexable{T}, i::Int, x::T, less::Callable{Tuple{T, T}, Bool}, len::Int, rev::Bool = false) where {T}
    while (l = heapleft(i)) <= len
        r = heapright(i)
        j = r > len || before(less, rev, xs[l], xs[r]) ? l : r
        before(less, rev, xs[j], x) || break
        xs[i] = xs[j]
        i = j
    end
    xs[i] = x
    return nothing
end
# Binary min-heap percolate up.
function percolate_up!(xs::MutableIndexable{T}, i::Int, x::T, less::Callable{Tuple{T, T}, Bool}) where {T}
    while (j = heapparent(i)) >= 1
        less(x, xs[j]) || break
        xs[i] = xs[j]
        i = j
    end
    xs[i] = x
    return nothing
end

"Turn a one-based collection into a binary min-heap by `less`, in linear time."
heapify!(xs::MutableIndexable{T}, less::Callable{Tuple{T, T}, Bool}) where {T} = _heapify!(xs, less, false)
@declare heapify!(xs::MutableIndexable{T}, less::Callable{Tuple{T, T}, Bool})::Nothing where {T}
function _heapify!(xs::MutableIndexable{T}, less::Callable{Tuple{T, T}, Bool}, rev::Bool)::Nothing where {T}
    firstindex(xs) == 1 || throw(ArgumentError("a heap needs a one-based collection"))
    n = length(xs)
    for i in heapparent(n):-1:1
        percolate_down!(xs, i, xs[i], less, n, rev)
    end
    return nothing
end

"Push `x` into a heap-ordered vector, preserving the heap property."
function heappush!(xs::Vector{T}, x::T, less::Callable{Tuple{T, T}, Bool})::Nothing where {T}
    push!(xs, x)
    percolate_up!(xs, length(xs), x, less)
    return nothing
end

"Remove and return the lowest ordered element of a heap-ordered vector."
function heappop!(xs::Vector{T}, less::Callable{Tuple{T, T}, Bool})::T where {T}
    x = xs[1]
    y = pop!(xs)
    if !isempty(xs)
        percolate_down!(xs, 1, y, less, length(xs))
    end
    return x
end

function isheap(xs::Indexable{T}, less::Callable{Tuple{T, T}, Bool})::Bool where {T}
    firstindex(xs) == 1 || throw(ArgumentError("a heap needs a one-based collection"))
    n = length(xs)
    for i in 1:div(n, 2)
        if less(xs[heapleft(i)], xs[i]) ||
           (heapright(i) <= n && less(xs[heapright(i)], xs[i]))
            return false
        end
    end
    return true
end

"A binary heap: its first element is the least by `less`."
struct Heap{T, F <: Callable{Tuple{T, T}, Bool}}
    less::F
    valtree::Vector{T}
end
function Heap(less::F, xs::Vector{T}) where {T, F <: Callable{Tuple{T, T}, Bool}}
    v = copy(xs)
    heapify!(v, less)
    return Heap{T, F}(less, v)
end
function Base.push!(h::Heap{T, F}, x::T) where {T, F <: Callable{Tuple{T, T}, Bool}}
    heappush!(h.valtree, x, h.less)
    return h
end
function Base.pop!(h::Heap{T, F})::T where {T, F <: Callable{Tuple{T, T}, Bool}}
    return heappop!(h.valtree, h.less)
end

"The first `n` values of `arr` in the order `less`."
function nextreme(less::Callable{Tuple{T, T}, Bool}, n::Int, arr::Vector{T})::Vector{T} where {T}
    if n <= 0
        return T[] # sort(arr)[1:n] returns [] for n <= 0
    elseif n >= length(arr)
        return sort(arr; lt = less)
    end
    buffer = arr[1:n]
    _heapify!(buffer, less, true)
    for i in n+1:length(arr)
        xi = arr[i]
        if less(xi, buffer[1])
            percolate_down!(buffer, 1, xi, less, n, true)
        end
    end
    return sort!(buffer; lt = less)
end
end
