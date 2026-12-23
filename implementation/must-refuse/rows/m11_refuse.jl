# M11 (ne10, 489): `invoke` with keywords
(id = "M11", way = "`invoke` with keywords", finding = "ne10, 489", expect = :refuse,
 package = raw"""
module N10_M11
using TraitWorld
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (invoke(sort, Tuple{Any}, [x]; rev = true); 0)
end
""",
 check = (:holds, raw"""try N10_M11.e(1); true catch; false end"""))
