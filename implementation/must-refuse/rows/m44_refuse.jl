# M44 (ne10): a call whose every returning run gives one constant, at constants where every run raises
(id = "M44", way = "a call whose every returning run gives one constant, at constants where every run raises", finding = "ne10", expect = :refuse, deviation = "T-215",
 package = raw"""
module N10_M44
using TraitWorld
@enforce_fully_typed @trait_module
export e
e(x::Int)::Bool = any(nothing, "12")
end
""",
 check = (:holds, raw"""try N10_M44.e(1); true catch; false end"""))
