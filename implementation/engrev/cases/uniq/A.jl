module A
using TraitWorld
@enforce_fully_typed @trait_module
export entries
"How many items there are; with `strict`, 0 where one stands twice."
function entries(v::Vector{T}, strict::Bool)::Int where {T}
    if strict && !allunique(v)
        return 0
    end
    return length(v)
end
end
