# CF25 (chk4): code given to Julia's code, one of its answers no method there takes
(id = "CF25", way = "code given to Julia's code, one of its answers no method there takes", finding = "chk4", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CF25
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(d::Dict{T, Int}, k::T)::Int where {T}
return get!(() -> k isa Int ? "a" : 1, d, k)
end

end
""",
 check = (:holds, raw"""try; Core.eval(N_CF25, :(g(Dict(1 => 1), 2))); true; catch; false; end"""))
