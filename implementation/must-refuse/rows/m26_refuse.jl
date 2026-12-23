# M26 (ne10, 483): an untyped keyword
(id = "M26", way = "an untyped keyword", finding = "ne10, 483", expect = :refuse,
 package = raw"""
module N10_M26
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; k = "a")::Int = o(k)
end
""",
 check = (:holds, raw"""try N10_M26.e(1; k = 2); true catch; false end"""))
