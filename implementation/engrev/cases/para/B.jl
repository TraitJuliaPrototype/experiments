module B
using TraitWorld
@enforce_fully_typed @trait_module
export Tagged
struct Tagged{E}
    a::Int
    e::E
end
function Base.:(==)(p::Tagged{E}, q::Tagged{E})::Bool where {E}
    return p.a == q.a
end
@implement Base.Equatable Tagged{E} where {E}
end
