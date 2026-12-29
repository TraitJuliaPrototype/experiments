# chk1, gate n257: a package whose check passes: a sort at a bound that states it, and an assumption
module CLack
using TraitWorld
@enforce_fully_typed @trait_module
export so, total
function so(v::Vector{T})::Vector{T} where {T <: Comparable}
    return sort(v)
end
function total(v::Vector{F})::F where {F <: FloatLike}
    return @assume foldr(+, v)::F
end
end
