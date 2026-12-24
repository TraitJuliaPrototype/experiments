# CF7 (chk4): the same at an open variable outside the bound
(id = "CF7", way = "the same at an open variable outside the bound", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF7W
using TraitWorld
@enforce_fully_typed @trait_module
export B
struct B{T <: FloatLike}; x::T; end
end
module N_CF7
using TraitWorld
using ..N_CF7W; const D = N_CF7W
@enforce_fully_typed @trait_module
export g
function g(x::T)::B{T} where {T}
return B(x)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF7, :(g("a"))); true; catch; false; end"""))
