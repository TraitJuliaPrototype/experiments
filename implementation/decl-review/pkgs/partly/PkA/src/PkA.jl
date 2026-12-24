module PkA
using TraitWorld
@enforce_fully_typed @trait_module
export f, H
struct H{T}; v::AbstractVector{T}; end
function f(h::H{T})::Int where {T}
v = h.v
return isempty(v) ? 1 : 2
end
end
