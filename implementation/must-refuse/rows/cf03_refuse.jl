# CF3 (chk4): a function's result that is not the one stated
(id = "CF3", way = "a function's result that is not the one stated", finding = "chk4", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CF3
using TraitWorld
@enforce_fully_typed @trait_module
@noinline ap(h::Callable{Tuple{Vector{Float64}}, Int}, v::Vector{Float64})::Int = h(v)
export g
g(v::Vector{Float64})::Int = ap(x -> (@. x = 2x), v)
end
""",
 check = (:holds, raw"""try; Core.eval(N_CF3, :(g([1.0]))); true; catch; false; end"""))
