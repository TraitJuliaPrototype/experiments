# CF13 (chk4): the same by `isnothing`, at known types
(id = "CF13", way = "the same by `isnothing`, at known types", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF13
using TraitWorld
@enforce_fully_typed @trait_module
struct K; a::Union{Int, Nothing}; b::Int; end
export K
export g
function g(h::K)::Int
return isnothing(h.a) ? h.b : h.a + h.b
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF13, :(g(K(1, 2)))); Core.eval(N_CF13, :(g(K(nothing, 2)))); true; catch; false; end"""))
