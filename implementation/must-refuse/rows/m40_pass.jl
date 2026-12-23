# M40 (ne10, 452): another checked package's keyword function
(id = "M40", way = "another checked package's keyword function", finding = "ne10, 452", expect = :pass, deviation = "T-247",
 package = raw"""
module N10_M40D
using TraitWorld
@enforce_fully_typed @trait_module
export d, dk, K, HOOK
d(x::Int)::Int = x + 1
dk(x::Int; k::Int = 1)::Int = x + k
struct K; x::Int; end
Base.:(==)(a::K, b::K)::Bool = a.x == b.x
const HOOK = Any[]
end
module N10_M40
using TraitWorld, ..N10_M40D
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = dk(x; k = 2) + dk(x)
end
""",
 check = (:holds, raw"""try N10_M40.e(1); true catch; false end"""))
