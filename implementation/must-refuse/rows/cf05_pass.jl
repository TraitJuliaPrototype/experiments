# CF5 (chk4): another package's type made by Julia's implicit constructor
(id = "CF5", way = "another package's type made by Julia's implicit constructor", finding = "chk4", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CF5W
using TraitWorld
@enforce_fully_typed @trait_module
export Q
struct Q{T}; items::Vector{T}; n::Int; end
end
module N_CF5
using TraitWorld
using ..N_CF5W; const D = N_CF5W
@enforce_fully_typed @trait_module
export g
function g(v::Vector{T})::Q{T} where {T}
return Q{T}(v, 1)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF5, :(g([1]))); true; catch; false; end"""))
