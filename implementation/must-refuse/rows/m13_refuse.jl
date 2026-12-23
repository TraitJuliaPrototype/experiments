# M13 (ne10, 489): a call of a value whose type names no function
(id = "M13", way = "a call of a value whose type names no function", finding = "ne10, 489", expect = :refuse,
 package = raw"""
module N10_M13D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
h(x::Int) = push!(Int[], "x")[1]
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M13
using TraitWorld, ..N10_M13D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (r = Ref{Any}(N10_M13D.h); r[](x); 0)
end
""",
 check = (:holds, raw"""try N10_M13.e(1); true catch; false end"""))
