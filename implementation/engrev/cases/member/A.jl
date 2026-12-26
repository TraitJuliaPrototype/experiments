"A container of things that can be compared for equality."
module A
using TraitWorld
@enforce_fully_typed @trait_module
export Box, box
struct Box{T}
    v::T
end
function box(x::T)::Box{T} where {T<:Base.Equatable}
    return Box(x)
end
end
