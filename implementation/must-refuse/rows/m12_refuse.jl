# M12 (ne10, 489): `Core.eval` of an expression
(id = "M12", way = "`Core.eval` of an expression", finding = "ne10, 489", expect = :refuse, deviation = "T-246",
 package = raw"""
module N10_M12
using TraitWorld
@enforce_fully_typed @trait_module
export e
bad(x::Int) = push!(Int[], "x")[1]
good(x::Int)::Int = x + 1
e(x::Int)::Int = (Core.eval(@__MODULE__, :(bad(1))); 0)
end
""",
 check = (:holds, raw"""try N10_M12.e(1); true catch; false end"""))
