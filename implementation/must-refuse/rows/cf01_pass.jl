# CF1 (chk4): a function called for its effect: its result is dropped
(id = "CF1", way = "a function called for its effect: its result is dropped", finding = "chk4", expect = :pass,
 package = raw"""
module N_CF1
using TraitWorld
@enforce_fully_typed @trait_module
@noinline ap(h::Callable{Tuple{Vector{Float64}}, Nothing}, v::Vector{Float64})::Int = (r = h(v); r === nothing ? 1 : 2)
export g
g(v::Vector{Float64})::Int = ap(x -> (@. x = 2x), v)
end
""",
 check = (:holds, raw"""try; Core.eval(N_CF1, :(g([1.0]) === 1 || throw(TypeError(:g, "", Int, 1)))); true; catch; false; end"""))
