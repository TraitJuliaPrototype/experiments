# M4 (ne10, 456): the same in a broadcast
(id = "M4", way = "the same in a broadcast", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M4P
export some, QK
some(x) = (Base.inferencebarrier(x > 0 ? "a" : 1) + 1; nothing)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
end
module N10_M4
using TraitWorld, ..N10_M4P
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (some.([x]); 0)
end
""",
 check = (:holds, raw"""try N10_M4.e(1); true catch; false end"""))
