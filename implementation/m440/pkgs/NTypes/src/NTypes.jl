module NTypes   # m440: the types; HT is no member of Q
using TraitWorld
export Q, HT, Fi, Node, Tree, Tw, held
@trait Q
struct HT; x::Int; end
struct Fi{T<:Q}; x::T; end
struct Node{T}; v::Fi{T}; end                                   # the same layout as `Tw`, once its field is right
struct Tw; v::HT; end
mutable struct Tree{T}; kids::Vector{Tree{T}}; leaf::Union{Nothing,Fi{T}}; end
# a type made with no application: what an image can keep while HT is no member
held(F) = typeintersect(Tuple{Type{T},F{T}} where T, Tuple{Type{HT},Any}).parameters[2]
end
