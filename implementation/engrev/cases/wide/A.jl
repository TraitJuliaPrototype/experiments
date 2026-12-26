module A
using TraitWorld
@enforce_fully_typed @trait_module
export holes
"How many items are missing, in words."
function holes(v::Vector{T})::String where {T}
    n = count(isnothing, v)
    return string(n + 1, " places")
end
end
