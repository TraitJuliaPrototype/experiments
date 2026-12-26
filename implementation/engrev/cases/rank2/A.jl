"A generic helper that forgets to state its bound: `T` must be `Comparable`."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export best
function best(v::Vector{T}, n::Int)::Vector{T} where {T}
    return sort(v; rev = true)[1:n]
end
end
