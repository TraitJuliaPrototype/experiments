# M3 (ne10, 456): a function of a package no check read, given to `foreach`
(id = "M3", way = "a function of a package no check read, given to `foreach`", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M3P
export some, QK
some(x) = (Base.inferencebarrier(x > 0 ? "a" : 1) + 1; nothing)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
end
module N10_M3
using TraitWorld, ..N10_M3P
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (foreach(some, (x,)); 0)
end
""",
 check = (:holds, raw"""try N10_M3.e(1); true catch; false end"""))
