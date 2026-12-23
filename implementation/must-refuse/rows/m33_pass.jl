# M33 (ne10, 456): `invoke` of a checked package's method
(id = "M33", way = "`invoke` of a checked package's method", finding = "ne10, 456", expect = :pass,
 package = raw"""
module N10_M33D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M33
using TraitWorld, ..N10_M33D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = invoke(d, Tuple{Int}, x)
end
""",
 check = (:holds, raw"""try N10_M33.e(1); true catch; false end"""))
