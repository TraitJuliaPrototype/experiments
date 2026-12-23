# M16 (ne10): a module's `__init__`
(id = "M16", way = "a module's `__init__`", finding = "ne10", expect = :refuse, deviation = "T-246",
 package = raw"""
module N10_M16
using TraitWorld
@enforce_fully_typed @trait_module
export e
bad(x::Int) = push!(Int[], "x")[1]
good(x::Int)::Int = x + 1
__init__() = (Base.inferencebarrier(true) || bad(1); nothing)
e(x::Int)::Int = x
end
""",
 check = (:holds, raw"""try N10_M16.__init__(); N10_M16.bad(1); true catch; false end"""))
