"A counter of what a column holds."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export tally, Cell, firstcell
struct Cell{T}
    v::T
end
function firstcell(v::Vector{T})::Cell{T} where {T}
    return Cell(v[1])
end
function tally(v::Vector{T})::Dict{T,Int} where {T}
    d = Dict(v[1] => 0)
    for x in v
        d[x] = get(d, x, 0) + 1
    end
    return d
end
end
