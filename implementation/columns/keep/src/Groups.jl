"""
What a script does with the columns of a table: put them in order, rank them, count, group and join by a key, and the first numbers one asks for.
"""
module Groups

using TraitWorld
@enforce_fully_typed @trait_module

export sorted, order, ranks, distinct, counts, Grouping, grouped, bykey, innerjoin, extent, mean, topk, locate

# order

"The values of `v` in ascending order, in a new vector."
function sorted(v::Vector{T}; rev::Bool = false)::Vector{T} where {T<:Comparable}
    return sort(v; rev)
end

"The positions that put `v` in order: `v[order(v)]` is `sorted(v)`."
function order(v::Vector{T}; rev::Bool = false)::Vector{Int} where {T<:Comparable}
    return sortperm(v; rev)
end

"The place of each value in the order. Equal values have the same place: 1, 2, 2, 4."
function ranks(v::Vector{T})::Vector{Int} where {T<:Comparable}
    p = order(v)
    r = zeros(Int, length(v))
    for k in eachindex(p)
        r[p[k]] = k > 1 && isequal(v[p[k]], v[p[k-1]]) ? r[p[k-1]] : k
    end
    return r
end

"The `k` greatest values, the greatest first."
function topk(v::Vector{T}, k::Int)::Vector{T} where {T<:Comparable}
    s = sorted(v; rev = true)
    return s[1:min(k, length(s))]
end

"The least and the greatest value."
function extent(v::Vector{T})::Tuple{T,T} where {T<:Comparable}
    return minimum(v), maximum(v)
end

"Where `x` stands in the sorted column `v`, or `nothing`."
function locate(v::Vector{T}, x::T)::Union{Nothing,Int} where {T<:Comparable}
    i = searchsortedfirst(v, x)
    return i <= length(v) && isequal(v[i], x) ? i : nothing
end

# values and keys

"Each value once, in the order they first stand."
function distinct(xs::Iterable{T})::Vector{T} where {T}
    seen = Set{T}()
    out = T[]
    for x in xs
        if !(x in seen)
            push!(seen, x)
            push!(out, x)
        end
    end
    return out
end

"How often each value stands among `xs`."
function counts(xs::Iterable{T})::Dict{T,Int} where {T}
    n = Dict{T,Int}()
    for x in xs
        n[x] = get(n, x, 0) + 1
    end
    return n
end

"The rows of a table by the value of a key: the keys as they first stand, and the rows of each."
struct Grouping{K}
    keys::Vector{K}
    rows::Dict{K,Vector{Int}}
end
Base.length(g::Grouping) = length(g.keys)

"The rows by the values of the key column `ks`."
function grouped(ks::Vector{K})::Grouping{K} where {K}
    rows = Dict{K,Vector{Int}}()
    for (i, k) in enumerate(ks)
        push!(get!(() -> Int[], rows, k), i)
    end
    return Grouping(distinct(ks), rows)
end

"The values of the column `vs` by the key that stands beside each in `ks`."
function bykey(ks::Vector{K}, vs::Vector{V})::Dict{K,Vector{V}} where {K,V}
    length(ks) == length(vs) || throw(DimensionMismatch("$(length(ks)) keys and $(length(vs)) values"))
    g = grouped(ks)
    out = Dict{K,Vector{V}}()
    for k in g.keys
        out[k] = vs[g.rows[k]]
    end
    return out
end

"The pairs of rows `(i, j)` at which the key columns `a` and `b` hold the same key, by `i` and then by `j`."
function innerjoin(a::Vector{K}, b::Vector{K})::Vector{Tuple{Int,Int}} where {K}
    right = grouped(b)
    out = Tuple{Int,Int}[]
    for (i, k) in enumerate(a)
        for j in get(right.rows, k, Int[])
            push!(out, (i, j))
        end
    end
    return out
end

# numbers

# kept: the columns that `Comparable` does not take, as their author would add them

"A column with gaps: the missing values last, as `sort` has them."
function sorted(v::Vector{Union{Missing,T}}; rev::Bool = false)::Vector{Union{Missing,T}} where {T<:Comparable}
    return sort(v; rev)
end
"A column of integers beside floats."
function sorted(v::Vector{Union{Int,Float64}}; rev::Bool = false)::Vector{Union{Int,Float64}}
    return sort(v; rev)
end
function order(v::Vector{Union{Missing,T}}; rev::Bool = false)::Vector{Int} where {T<:Comparable}
    return sortperm(v; rev)
end
function order(v::Vector{Union{Int,Float64}}; rev::Bool = false)::Vector{Int}
    return sortperm(v; rev)
end
"The mean of what has a value as a `Float64`: each value by itself, so a mixed column too."
function mean(v::Vector{T})::Float64 where {T<:Floatable}
    s = 0.0
    for x in v
        s += Float64(x)
    end
    return s / length(v)
end

end
