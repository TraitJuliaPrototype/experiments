# chk1, gate n257: a package whose check passes, and rests on a call that some type has no method for
module CLack
using TraitWorld
@enforce_fully_typed @trait_module
export so, total
function so(v::Vector{T})::Vector{T} where {T}
    return sort(v)
end
function total(v::Vector{F})::F where {F <: FloatLike}
    return @assume sum(v)::F
end
end
