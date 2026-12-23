# M19 (ne10): a generated entry whose body is another at another type
(id = "M19", way = "a generated entry whose body is another at another type", finding = "ne10", expect = :refuse,
 package = raw"""
module N10_M19
using TraitWorld
@enforce_fully_typed @trait_module
export e
o(s::String)::Int = 1
@generated e(x::T) where {T} = T === Int ? :(o(x)) : :(1)
end
""",
 check = (:holds, raw"""try N10_M19.e(1); true catch; false end"""))
