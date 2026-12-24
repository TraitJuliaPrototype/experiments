# CF7 (chk4): the same, an argument that may not convert to its field's type
(id = "CF7", way = "the same, an argument that may not convert to its field's type", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF7W
using TraitWorld
@enforce_fully_typed @trait_module
export SF
struct SF; b::Float64; end
end
module N_CF7
using TraitWorld
using ..N_CF7W; const D = N_CF7W
@enforce_fully_typed @trait_module
export g
function g(x::T)::Float64 where {T <: FloatLike}
return SF(x).b
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF7, :(g(1.0))); true; catch; false; end"""))
