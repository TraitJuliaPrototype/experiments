# CF6 (chk4): the same, its variable bounded
(id = "CF6", way = "the same, its variable bounded", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF6W
using TraitWorld
@enforce_fully_typed @trait_module
export B
struct B{T <: FloatLike}; x::T; end
end
module N_CF6
using TraitWorld
using ..N_CF6W; const D = N_CF6W
@enforce_fully_typed @trait_module
export g
function g(x::T)::B{T} where {T <: FloatLike}
return B(x)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF6, :(g(1.0))); true; catch; false; end"""))
