# M37 (ne10, 489): `invokelatest` of a named function
(id = "M37", way = "`invokelatest` of a named function", finding = "ne10, 489", expect = :pass,
 package = raw"""
module N10_M37D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M37
using TraitWorld, ..N10_M37D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (Base.invokelatest(d, x); 0)
end
""",
 check = (:holds, raw"""try N10_M37.e(1); true catch; false end"""))
