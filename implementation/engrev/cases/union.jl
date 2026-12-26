# T at a small union (a column with missing cells): does a passed entry run and build there?
using TraitWorld
module A
using TraitWorld
@enforce_fully_typed @trait_module
export Cell, firstcell, lastseen, pairup, Hist, tally, swapends!
struct Cell{T}; v::T; end
function firstcell(v::Vector{T})::Cell{T} where {T}
    return Cell(v[1])
end
"the last item, in a mutable place"
mutable struct Last{T}; x::T; n::Int; end
export Last
function lastseen(v::Vector{T})::Last{T} where {T}
    l = Last(v[1], 0)
    for x in v
        l.x = x; l.n += 1
    end
    return l
end
function pairup(v::Vector{T})::Vector{Tuple{T,T}} where {T}
    out = Tuple{T,T}[]
    for i in 2:length(v)
        push!(out, (v[i-1], v[i]))
    end
    return out
end
function tally(v::Vector{T})::Dict{T,Int} where {T}
    d = Dict(v[1] => 0)
    for x in v
        d[x] = get(d, x, 0) + 1
    end
    return d
end
end
println("A passes: ", TraitWorld.Bounds.passes(check_bounds(A)))
using .A
const V = Union{Missing,Float64}[1.0, missing, 2.0]
for f in (firstcell, lastseen, pairup, tally)
    r = try repr(f(V)) catch e; first(split(sprint(showerror, e), '\n')) end
    println(f, " at Vector{Union{Missing,Float64}}: ", r)
    println("   Float64: ", repr(f([1.0, 2.0])))
    rep = fully_typed(f, (Vector{Union{Missing,Float64}},)); println("   fully_typed: ", isfullytyped(rep)); isfullytyped(rep) || println(first(sprint(show, MIME"text/plain"(), rep), 1200))
end
