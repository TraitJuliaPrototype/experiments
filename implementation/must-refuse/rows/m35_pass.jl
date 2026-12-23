# M35 (ne10, 456): the module's own exported function given to `map`
(id = "M35", way = "the module's own exported function given to `map`", finding = "ne10, 456", expect = :pass,
 package = raw"""
module N10_M35
using TraitWorld
@enforce_fully_typed @trait_module
export e
export good
good(x::Int)::Int = x + 1
e(x::Int)::Int = (map(good, [x]); 0)
end
""",
 check = (:holds, raw"""try N10_M35.e(1); true catch; false end"""))
