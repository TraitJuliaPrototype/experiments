module PkA
using TraitWorld
@enforce_fully_typed @trait_module
export f, H
struct H{T}; v::AbstractVector{T}; end
function f(h::H{T})::T where {T}
v = h.v
return copy(v)[1]
end
end
