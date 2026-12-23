# M6 (ne10, 456): a function given to a call of Julia's that leaves it to dispatch (`map` at a `Vector{Any}`)
(id = "M6", way = "a function given to a call of Julia's that leaves it to dispatch (`map` at a `Vector{Any}`)", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M6D
using TraitWorld
@enforce_fully_typed @trait_module
export d, K, HOOK
d(x::Int)::Int = x + 1
h(x::Int) = push!(Int[], "x")[1]
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M6
using TraitWorld, ..N10_M6D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (map(N10_M6D.h, Any[x]); 0)
end
""",
 check = (:holds, raw"""try N10_M6.e(1); true catch; false end"""))
