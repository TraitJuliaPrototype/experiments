# M25 (ne10, 483): a required keyword
(id = "M25", way = "a required keyword", finding = "ne10, 483", expect = :refuse,
 package = raw"""
module N10_M25
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; k::Int)::Int = o(k)
end
""",
 check = (:holds, raw"""try N10_M25.e(1; k = 2); true catch; false end"""))
