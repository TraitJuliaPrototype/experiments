# M24 (ne10, 483): a keyword read at its default only, of a union type
(id = "M24", way = "a keyword read at its default only, of a union type", finding = "ne10, 483", expect = :refuse,
 package = raw"""
module N10_M24
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
e(x::Int; k::Union{Int,String} = "a")::Int = o(k)
end
""",
 check = (:holds, raw"""try N10_M24.e(1; k = 2); true catch; false end"""))
