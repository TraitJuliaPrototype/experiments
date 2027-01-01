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
function SortedMap{K,V}(pairs::Iterable{P}) where {K,V,P}
    m = SortedMap{K,V}()
    for p in pairs
        kv = @assume convert(Pair{K,V}, p)::Pair{K,V}
        m[kv.first] = kv.second        # F: (k, v) in pairs, m[k] = v
    end
    return m
end
SortedMap(pairs::Iterable{Pair{K,V}}) where {K,V} = SortedMap{K,V}(pairs)
SortedMap(pairs::Pair{K,V}...) where {K,V} = SortedMap{K,V}(Pair{K,V}[pairs...])        # F: SortedMap{K,V}(pairs)

# F: one function, `i, found = locate(m, k)`
"Where `k` is or belongs; and the last place no greater than it. (Keys are compared by `isless`, which no bound of `K` states.)"
place(m::SortedMap, k) = @assume searchsortedfirst(m.ks, k)::Int
upto(m::SortedMap, k) = @assume searchsortedlast(m.ks, k)::Int
"Whether `k` is at its place `i`."
holds(m::SortedMap, i::Int, k) = i <= length(m.ks) && isequal(m.ks[i], k)

# a key and a value as they are stored
keyof(::SortedMap{K}, k) where {K} = @assume convert(K, k)::K
valof(::SortedMap{K,V}, v) where {K,V} = @assume convert(V, v)::V

Base.length(m::SortedMap) = length(m.ks)
Base.keys(m::SortedMap) = m.ks
Base.values(m::SortedMap) = m.vs
Base.haskey(m::SortedMap, k) = holds(m, place(m, k), k)
function Base.iterate(m::SortedMap{K,V}, i::Int = 1) where {K,V}
    i > length(m.ks) && return nothing
    return Pair{K,V}(m.ks[i], m.vs[i]), i + 1        # R: m.ks[i] => m.vs[i], no Pair{K,V} where V is a Union
end

function Base.getindex(m::SortedMap, k)
    i = place(m, k)
    holds(m, i, k) || throw(KeyError(k))
    return m.vs[i]
end
function Base.get(m::SortedMap, k, default)
    i = place(m, k)
    return holds(m, i, k) ? m.vs[i] : default
end
function Base.get!(f::All{Function,Callable{Tuple{},V}}, m::SortedMap{K,V}, k) where {K,V}
    i = place(m, k)
    if !holds(m, i, k)
        insert!(m.vs, i, f())
        insert!(m.ks, i, keyof(m, k))
    end
    return m.vs[i]
end
Base.get!(m::SortedMap, k, default) = get!(() -> valof(m, default), m, k)
function Base.setindex!(m::SortedMap, v, k)
    i = place(m, k)
    if holds(m, i, k)
        m.vs[i] = valof(m, v)
    else
        insert!(m.ks, i, keyof(m, k))
        insert!(m.vs, i, valof(m, v))
    end
    return m
end
function Base.delete!(m::SortedMap, k)
    i = place(m, k)
    if holds(m, i, k)
        deleteat!(m.ks, i)
        deleteat!(m.vs, i)
    end
    return m
end
function Base.pop!(m::SortedMap{K,V}, k) where {K,V}
    v = @assume m[k]::V        # (`getindex` at a key of any type: the key's owner may have a method)
    delete!(m, k)
    return v
end
Base.empty!(m::SortedMap) = (empty!(m.ks); empty!(m.vs); m)
Base.empty(::SortedMap, ::Type{K}, ::Type{V}) where {K,V} = SortedMap{K,V}()
Base.copy(m::SortedMap{K,V}) where {K,V} = SortedMap{K,V}(m)

Base.first(m::SortedMap{K,V}) where {K,V} = Pair{K,V}(first(m.ks), first(m.vs))        # R: first(m.ks) => first(m.vs)
Base.last(m::SortedMap{K,V}) where {K,V} = Pair{K,V}(last(m.ks), last(m.vs))

"The greatest key that is no greater than `k`, or `nothing`."
function floorkey(m::SortedMap, k)
    i = upto(m, k)
    return i == 0 ? nothing : m.ks[i]
end
"The least key that is no less than `k`, or `nothing`."
function ceilkey(m::SortedMap, k)
    i = place(m, k)
    return i > length(m.ks) ? nothing : m.ks[i]
end
"The part of `m` whose keys lie from `lo` to `hi`, both included."
function between(m::SortedMap{K,V}, lo, hi) where {K,V}
    out = SortedMap{K,V}()
    r = place(m, lo):upto(m, hi)
    append!(out.ks, m.ks[r])
    append!(out.vs, m.vs[r])
    return out
end

"The same keys, each with `f` of its value."
function mapvalues(f::F, m::SortedMap) where {F}
    vs = map(f, m.vs)
    out = SortedMap{eltype(m.ks),eltype(vs)}()
    append!(out.ks, m.ks)
    append!(out.vs, vs)
    return out
end
function Base.filter!(pred::Callable{Tuple{Pair{K,V}},Bool}, m::SortedMap{K,V}) where {K,V}
    keep = Bool[pred(kv) for kv in m]        # F: [pred(kv) for kv in m]
    deleteat!(m.ks, .!keep)
    deleteat!(m.vs, .!keep)
    return m
end
"Every entry of `others` put into `m`; where both have a key, `combine(old, new)`."
function Base.mergewith!(combine::Callable{Tuple{V,V},V}, m::SortedMap{K,V}, others::All{AbstractDict,Reiterable{Pair{K,V}}}...) where {K,V}
    for other in others, kv in other        # F: (k, v) in other
        k, v = kv.first, kv.second
        m[k] = haskey(m, k) ? combine(m[k], v) : v
    end
    return m
end
function Base.merge!(m::SortedMap{K,V}, others::All{AbstractDict,Reiterable{Pair{K,V}}}...) where {K,V}
    # F: mergewith!((old, new) -> new, m, others...)
    for other in others, kv in other
        m[kv.first] = kv.second
    end
    return m
end

"""
    groupby(f, items)

The items by `f(item)`: a `SortedMap` from each key to the vector of its items, in their order.
"""
function groupby(f::F, items) where {F}
    ks = map(f, items)
    out = SortedMap{eltype(ks),Vector{eltype(items)}}()
    for (k, x) in zip(ks, items)
        push!(get!(() -> eltype(items)[], out, k), x)
    end
    return out
end
"How often each item occurs."
function countmap(items::Iterable{X}) where {X}
    out = SortedMap{X,Int}()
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
    names = @assume string.(m.ks)::Vector{String}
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
