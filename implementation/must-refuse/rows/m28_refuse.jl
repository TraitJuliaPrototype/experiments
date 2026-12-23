# M28 (ne10, 483): a keyword's default that reads another keyword
(id = "M28", way = "a keyword's default that reads another keyword", finding = "ne10, 483", expect = :refuse,
 package = raw"""
module N10_M28
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; a = "s", b = o(a))::Int = b
end
""",
 check = (:holds, raw"""try N10_M28.e(1; a = 2); true catch; false end"""))
