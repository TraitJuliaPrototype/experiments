# M32 (ne10, 456): a checked package's function given to `map`, `foreach` and a broadcast
(id = "M32", way = "a checked package's function given to `map`, `foreach` and a broadcast", finding = "ne10, 456", expect = :pass,
 package = raw"""
module N10_M32D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M32
using TraitWorld, ..N10_M32D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (map(d, [x]); foreach(d, (x,)); d.([x]); 0)
end
""",
 check = (:holds, raw"""try N10_M32.e(1); true catch; false end"""))
