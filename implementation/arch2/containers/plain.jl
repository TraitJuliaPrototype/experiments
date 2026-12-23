# E-944: the plain layer (rule 20's `OldPkg`): DataStructures' API at the accumulator and the binary heap, forwarding to the trait layer.
# It converts keys, counts and elements, takes orderings and keywords, and holds the folds and aliases.
module DataStructures
using TraitWorld: compiled_for, Compiled, Iterable
using Base: lt, Ordering, ForwardOrdering, Forward, ReverseOrdering, Reverse
import ..TraitCounters as TC
import ..TraitHeaps as TH
using ..TraitCounters: Accumulator, MultiplicityException
export Accumulator, counter, reset!, inc!, dec!, AbstractHeap, extract_all!, extract_all_rev!, BinaryHeap, BinaryMinHeap, BinaryMaxHeap,
    nlargest, nsmallest, heapify!, heapify, heappop!, heappush!, isheap

## the accumulator
TC.Accumulator(map::AbstractDict{K, V}) where {K, V} = Accumulator{K, V}(Dict{K, V}(map))
function TC.Accumulator(p::Pair, ps::Pair...)
    a = Accumulator(Dict(p))
    for (k, v) in ps; inc!(a, k, v); end
    return a
end
counter(T::Type) = Accumulator{T, Int}()
counter(d::AbstractDict{T, V}) where {T, V <: Integer} = Accumulator(d)
counter(seq) = TC.counter(seq isa Iterable ? seq : collect(seq))
Base.get(ct::Accumulator, x, default) = get(ct.map, x, default)
Base.getindex(ct::Accumulator{K, V}, x) where {K, V} = get(ct.map, x, zero(V))
Base.setindex!(ct::Accumulator{K, V}, v, x) where {K, V} = ct[convert(K, x)] = convert(V, v)
Base.haskey(ct::Accumulator, x) = haskey(ct.map, x)
Base.values(ct::Accumulator) = values(ct.map)
Base.sum(ct::Accumulator) = sum(values(ct.map))
inc!(ct::Accumulator{K, V}, x, v::Number = one(V)) where {K, V} = TC.inc!(ct, convert(K, x), convert(V, v))
dec!(ct::Accumulator{K, V}, x, v::Number = one(V)) where {K, V} = TC.dec!(ct, convert(K, x), convert(V, v))
Base.push!(ct::Accumulator, x) = inc!(ct, x)
Base.push!(ct::Accumulator, x, a::Number) = inc!(ct, x, a)
Base.push!(ct::Accumulator, x::Pair) = inc!(ct, x)
reset!(ct::Accumulator{K}, x) where {K} = haskey(ct, x) ? TC.reset!(ct, convert(K, x)) : zero(valtype(ct))
as(::Accumulator{K, V}, b::Accumulator) where {K, V} = Accumulator{K, V}(Dict{K, V}(b.map))
Base.merge!(a::Accumulator, b::Accumulator) = merge!(a, as(a, b))
Base.merge!(a::Accumulator, bs::Accumulator...) = foldl(merge!, bs; init = a)
Base.merge(a::Accumulator, bs::Accumulator...) = merge!(copy(a), bs...)
nlargest(acc::Accumulator, n = length(acc)) = TC.nlargest(acc, n)
nsmallest(acc::Accumulator, n = length(acc)) = partialsort!(collect(acc), 1:n, by = last)
Base.setdiff(a::Accumulator, b::Accumulator) = setdiff(a, as(a, b))
Base.issubset(a::Accumulator, b::Accumulator) = issubset(a, as(a, b))
Base.union!(a::Accumulator, b::Accumulator) = union!(a, as(a, b))
Base.union(a::Accumulator, bs::Accumulator...) = foldl(union!, bs; init = copy(a))
Base.intersect!(a::Accumulator, b::Accumulator) = intersect!(a, as(a, b))
Base.intersect(a::Accumulator, bs::Accumulator...) = foldl(intersect!, bs; init = copy(a))

## the binary heap: an ordering is given to the trait layer as the function `less`, compiled for it
struct FasterForward <: Ordering end
Base.lt(o::FasterForward, a, b) = a < b
struct FasterReverse <: Ordering end
Base.lt(o::FasterReverse, a, b) = a > b
struct Less{O <: Ordering} <: Function
    o::O
end
(l::Less)(a, b) = lt(l.o, a, b)
less(o::Ordering) = compiled_for(Less(o))

heapify!(xs::AbstractVector, o::Ordering = Forward) = (TH.heapify!(xs, less(o)); xs)
heapify(xs::AbstractVector, o::Ordering = Forward) = heapify!(copyto!(similar(xs), xs), o)
heappush!(xs::Vector{T}, x, o::Ordering = Forward) where {T} = (TH.heappush!(xs, convert(T, x), less(o)); xs)
heappop!(xs::Vector, o::Ordering = Forward) = TH.heappop!(xs, less(o))
isheap(xs::AbstractVector, o::Ordering = Forward) = TH.isheap(xs, less(o))

abstract type AbstractHeap{VT} end
Base.eltype(::Type{<:AbstractHeap{T}}) where {T} = T
struct BinaryHeap{T, O <: Ordering} <: AbstractHeap{T}
    ordering::O
    heap::TH.Heap{T, Compiled{Less{O}}}
end
const DefaultReverseOrdering = ReverseOrdering{ForwardOrdering}
BinaryHeap{T}(o::O, xs::AbstractVector = T[]) where {T, O <: Ordering} = BinaryHeap{T, O}(o, TH.Heap(less(o), Vector{T}(xs)))
BinaryHeap(o::Ordering, xs::AbstractVector{T}) where {T} = BinaryHeap{T}(o, xs)
BinaryHeap{T, O}(xs::AbstractVector = T[]) where {T, O <: Ordering} = BinaryHeap{T}(O(), xs)
BinaryHeap{T, DefaultReverseOrdering}(xs::AbstractVector = T[]) where {T} = BinaryHeap{T}(Reverse, xs)
const BinaryMinHeap{T} = BinaryHeap{T, ForwardOrdering}
const BinaryMaxHeap{T} = BinaryHeap{T, DefaultReverseOrdering}
BinaryMinHeap(xs::AbstractVector{T}) where {T} = BinaryMinHeap{T}(xs)
BinaryMaxHeap(xs::AbstractVector{T}) where {T} = BinaryMaxHeap{T}(xs)
Base.getproperty(h::BinaryHeap, s::Symbol) = s === :valtree ? getfield(h, :heap).valtree : getfield(h, s)
Base.length(h::BinaryHeap) = length(h.valtree)
Base.isempty(h::BinaryHeap) = isempty(h.valtree)
Base.push!(h::BinaryHeap{T}, v) where {T} = (push!(h.heap, convert(T, v)); h)
Base.first(h::BinaryHeap) = h.valtree[1]
Base.pop!(h::BinaryHeap) = pop!(h.heap)
Base.empty!(h::BinaryHeap) = (empty!(h.valtree); h)
Base.sizehint!(h::BinaryHeap, n::Integer) = (sizehint!(h.valtree, n); h)
extract_all!(h::AbstractHeap{T}) where {T} = T[pop!(h) for _ in 1:length(h)]
extract_all_rev!(h::AbstractHeap) = reverse!(extract_all!(h))

nextreme(o::Ordering, n::Int, arr::AbstractVector{T}) where {T} = TH.nextreme(less(o), n, Vector{T}(arr))
nlargest(n::Int, arr::AbstractVector; lt = isless, by = identity) = nextreme(ReverseOrdering(Base.ord(lt, by, nothing)), n, arr)
nsmallest(n::Int, arr::AbstractVector; lt = isless, by = identity) = nextreme(Base.ord(lt, by, nothing), n, arr)
end
