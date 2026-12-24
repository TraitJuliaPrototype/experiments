"""
A dictionary that keeps its keys in order, in two vectors.
"""
module SortedMaps

using TraitWorld
@warn_not_fully_typed @trait_module

export SortedMap, floorkey, ceilkey, between, mapvalues, groupby, countmap

struct SortedMap{K,V} <: AbstractDict{K,V}
    ks::Vector{K}
    vs::Vector{V}
    SortedMap{K,V}() where {K,V} = new{K,V}(K[], V[])
end
function SortedMap{K,V}(pairs) where {K,V}
    m = SortedMap{K,V}()
    for (k, v) in pairs
        m[k] = v
    end
    return m
end
SortedMap(pairs::AbstractVector{Pair{K,V}}) where {K,V} = SortedMap{K,V}(pairs)
SortedMap(pairs::Pair{K,V}...) where {K,V} = SortedMap{K,V}(pairs)
SortedMap(d::AbstractDict{K,V}) where {K,V} = SortedMap{K,V}(d)

"Where `k` is or belongs, and whether it is there."
function locate(m::SortedMap, k)
    i = searchsortedfirst(m.ks, k)
    return i, i <= length(m.ks) && isequal(m.ks[i], k)
end

Base.length(m::SortedMap) = length(m.ks)
Base.keys(m::SortedMap) = m.ks
Base.values(m::SortedMap) = m.vs
Base.haskey(m::SortedMap, k) = locate(m, k)[2]
function Base.iterate(m::SortedMap, i = 1)
    i > length(m.ks) && return nothing
    return m.ks[i] => m.vs[i], i + 1
end

function Base.getindex(m::SortedMap, k)
    i, found = locate(m, k)
    found || throw(KeyError(k))
    return m.vs[i]
end
function Base.get(m::SortedMap, k, default)
    i, found = locate(m, k)
    return found ? m.vs[i] : default
end
function Base.get!(f::Function, m::SortedMap, k)
    i, found = locate(m, k)
    if !found
        insert!(m.vs, i, f())
        insert!(m.ks, i, k)
    end
    return m.vs[i]
end
Base.get!(m::SortedMap, k, default) = get!(() -> default, m, k)
function Base.setindex!(m::SortedMap, v, k)
    i, found = locate(m, k)
    if found
        m.vs[i] = v
    else
        insert!(m.ks, i, k)
        insert!(m.vs, i, v)
    end
    return m
end
function Base.delete!(m::SortedMap, k)
    i, found = locate(m, k)
    if found
        deleteat!(m.ks, i)
        deleteat!(m.vs, i)
    end
    return m
end
function Base.pop!(m::SortedMap, k)
    v = m[k]
    delete!(m, k)
    return v
end
Base.empty!(m::SortedMap) = (empty!(m.ks); empty!(m.vs); m)
Base.empty(::SortedMap, ::Type{K}, ::Type{V}) where {K,V} = SortedMap{K,V}()
Base.copy(m::SortedMap{K,V}) where {K,V} = SortedMap{K,V}(m)

Base.first(m::SortedMap) = first(m.ks) => first(m.vs)
Base.last(m::SortedMap) = last(m.ks) => last(m.vs)

"The greatest key that is no greater than `k`, or `nothing`."
function floorkey(m::SortedMap, k)
    i = searchsortedlast(m.ks, k)
    return i == 0 ? nothing : m.ks[i]
end
"The least key that is no less than `k`, or `nothing`."
function ceilkey(m::SortedMap, k)
    i = searchsortedfirst(m.ks, k)
    return i > length(m.ks) ? nothing : m.ks[i]
end
"The part of `m` whose keys lie from `lo` to `hi`, both included."
function between(m::SortedMap{K,V}, lo, hi) where {K,V}
    out = SortedMap{K,V}()
    r = searchsortedfirst(m.ks, lo):searchsortedlast(m.ks, hi)
    append!(out.ks, m.ks[r])
    append!(out.vs, m.vs[r])
    return out
end

"The same keys, each with `f` of its value."
function mapvalues(f, m::SortedMap)
    vs = map(f, m.vs)
    out = SortedMap{eltype(m.ks),eltype(vs)}()
    append!(out.ks, m.ks)
    append!(out.vs, vs)
    return out
end
function Base.filter!(pred, m::SortedMap)
    keep = [pred(kv) for kv in m]
    deleteat!(m.ks, .!keep)
    deleteat!(m.vs, .!keep)
    return m
end
"Every entry of `others` put into `m`; where both have a key, `combine(old, new)`."
function Base.mergewith!(combine, m::SortedMap, others::AbstractDict...)
    for other in others, (k, v) in other
        m[k] = haskey(m, k) ? combine(m[k], v) : v
    end
    return m
end
Base.merge!(m::SortedMap, others::AbstractDict...) = mergewith!((old, new) -> new, m, others...)

"""
    groupby(f, items)

The items by `f(item)`: a `SortedMap` from each key to the vector of its items, in their order.
"""
function groupby(f, items)
    ks = map(f, items)
    out = SortedMap{eltype(ks),Vector{eltype(items)}}()
    for (k, x) in zip(ks, items)
        push!(get!(() -> eltype(items)[], out, k), x)
    end
    return out
end
"How often each item occurs."
function countmap(items)
    out = SortedMap{eltype(items),Int}()
    for x in items
        out[x] = get(out, x, 0) + 1
    end
    return out
end

function Base.show(io::IO, m::SortedMap)
    print(io, "SortedMap(")
    join(io, (string(repr(k), " => ", repr(v)) for (k, v) in m), ", ")
    print(io, ")")
end
function Base.show(io::IO, ::MIME"text/plain", m::SortedMap)
    print(io, "SortedMap of ", length(m), length(m) == 1 ? " entry" : " entries")
    isempty(m) && return
    names = string.(m.ks)
    width = maximum(textwidth, names)
    for (name, v) in zip(names, m.vs)
        print(io, "\n  ", rpad(name, width), " => ", v)
    end
end

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    let m = SortedMap("b" => 1.0, "a" => 2.0)
        m["c"] = 3.0; get(m, "z", 0.0); delete!(m, "a"); string(m); sprint(show, MIME"text/plain"(), m)
        mapvalues(abs, m); groupby(length, ["one", "three"]); countmap([1, 2, 1])
    end
end

end
