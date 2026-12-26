"A generic helper on columns: how many items there are, 0 where one is missing."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export complete
function complete(v::Vector{T})::Int where {T}
    if any(isnothing, v)
        return 0
    end
    return length(v)
end
end
