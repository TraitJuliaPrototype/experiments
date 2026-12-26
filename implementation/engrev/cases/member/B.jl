"A type with a parameter that joins `Equatable`."
module B
using TraitWorld
@enforce_fully_typed @trait_module
export Tagged
struct Tagged{E}
    id::Int
    e::E
end
function Base.:(==)(p::Tagged{E}, q::Tagged{E})::Bool where {E}
    return p.id == q.id
end
@implement Base.Equatable Tagged{E} where {E}
end
