# M18 (ne10): a generated function's generator that raises
(id = "M18", way = "a generated function's generator that raises", finding = "ne10", expect = :refuse,
 package = raw"""
module N10_M18
using TraitWorld
@enforce_fully_typed @trait_module
export e
@generated g(y) = push!(Int[], "x")
e(x::Int)::Int = (g(x); 0)
end
""",
 check = (:holds, raw"""try N10_M18.e(1); true catch; false end"""))
