# CF4 (chk4): the dropped result used as a value
(id = "CF4", way = "the dropped result used as a value", finding = "chk4", expect = :refuse,
 package = raw"""
module N_CF4
using TraitWorld
@enforce_fully_typed @trait_module
@noinline ap(h::Callable{Tuple{Vector{Float64}}, Nothing}, v::Vector{Float64})::Float64 = h(v)[1]
export g
g(v::Vector{Float64})::Float64 = ap(x -> (@. x = 2x), v)
end
""",
 check = (:holds, raw"""try; Core.eval(N_CF4, :(g([1.0]))); true; catch; false; end"""))
