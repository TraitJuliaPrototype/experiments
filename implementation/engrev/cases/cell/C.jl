module C
using TraitWorld, A
@enforce_fully_typed @trait_module
export kinds
function kinds(column::Vector{Union{Missing,Float64}})::Int
    return length(tally(column))
end
end
