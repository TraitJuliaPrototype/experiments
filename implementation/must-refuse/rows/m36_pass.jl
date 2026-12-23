# M36 (ne10, 456): a constructor given to `map`
(id = "M36", way = "a constructor given to `map`", finding = "ne10, 456", expect = :pass,
 package = raw"""
module N10_M36D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M36
using TraitWorld, ..N10_M36D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (map(K, [x]); 0)
end
""",
 check = (:holds, raw"""try N10_M36.e(1); true catch; false end"""))
