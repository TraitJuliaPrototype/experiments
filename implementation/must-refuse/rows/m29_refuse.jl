# M29 (ne10, 483): keywords of any name, `k...`
(id = "M29", way = "keywords of any name, `k...`", finding = "ne10, 483", expect = :refuse,
 package = raw"""
module N10_M29
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; k...)::Int = isempty(k) ? 1 : o(x)
end
""",
 check = (:holds, raw"""try N10_M29.e(1; a = 1); true catch; false end"""))
