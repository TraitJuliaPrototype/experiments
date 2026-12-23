# M42 (ne10, 483): a keyword's default that reads another keyword, both typed
(id = "M42", way = "a keyword's default that reads another keyword, both typed", finding = "ne10, 483", expect = :pass, deviation = "T-247",
 package = raw"""
module N10_M42
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; a::String = "s", b::Int = o(a))::Int = b
end
""",
 check = (:holds, raw"""try N10_M42.e(1; a = "t"); true catch; false end"""))
