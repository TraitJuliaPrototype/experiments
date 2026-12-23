# M34 (ne10, 456): `in` with a checked package's `==`
(id = "M34", way = "`in` with a checked package's `==`", finding = "ne10, 456", expect = :pass,
 package = raw"""
module N10_M34D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M34
using TraitWorld, ..N10_M34D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = K(x) in [K(x)] ? 1 : 0
end
""",
 check = (:holds, raw"""try N10_M34.e(1); true catch; false end"""))
