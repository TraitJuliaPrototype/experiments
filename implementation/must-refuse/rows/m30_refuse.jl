# M30 (ne10, 452): a keyword another checked package's function has not
(id = "M30", way = "a keyword another checked package's function has not", finding = "ne10, 452", expect = :refuse,
 package = raw"""
module N10_M30D
using TraitWorld
@enforce_fully_typed @trait_module
export d, dk, K, HOOK
d(x::Int)::Int = x + 1
dk(x::Int; k::Int = 1)::Int = x + k
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M30
using TraitWorld, ..N10_M30D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (dk(x; q = 2); 0)
end
""",
 check = (:holds, raw"""try N10_M30.e(1); true catch; false end"""))
