# M31 (ne10, 452): a keyword outside its declared type
(id = "M31", way = "a keyword outside its declared type", finding = "ne10, 452", expect = :refuse,
 package = raw"""
module N10_M31D
using TraitWorld
@enforce_fully_typed @trait_module
export d, dk, K, HOOK
d(x::Int)::Int = x + 1
dk(x::Int; k::Int = 1)::Int = x + k
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M31
using TraitWorld, ..N10_M31D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (dk(x; k = "a"); 0)
end
""",
 check = (:holds, raw"""try N10_M31.e(1); true catch; false end"""))
