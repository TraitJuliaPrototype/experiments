# M8 (ne10, 456): a function kept for later (`Timer`)
(id = "M8", way = "a function kept for later (`Timer`)", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M8P
export some, QK
some(x) = (Base.inferencebarrier(x > 0 ? "a" : 1) + 1; nothing)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
end
module N10_M8
using TraitWorld, ..N10_M8P
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (close(Timer(some, 100.0)); some(1); 0)
end
""",
 check = (:holds, raw"""try N10_M8.e(1); true catch; false end"""))
