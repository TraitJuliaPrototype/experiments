"A function that takes a function of its element, bounded."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export score
function score(x::T, f::Callable{Tuple{T},Int}, v::Vector{T})::Int where {T<:Base.Equatable}
    return x == v[1] ? f(x) : 0
end
end
