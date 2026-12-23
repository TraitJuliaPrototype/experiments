# M2 (ne10, 456): a function of a checked package that no entry reaches, given to `map`
(id = "M2", way = "a function of a checked package that no entry reaches, given to `map`", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M2D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
h(x::Int) = push!(Int[], "x")[1]
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M2
using TraitWorld, ..N10_M2D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (map(N10_M2D.h, [x]); 0)
end
""",
 check = (:holds, raw"""try N10_M2.e(1); true catch; false end"""))
