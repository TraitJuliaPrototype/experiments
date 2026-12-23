# M1 (ne10, 456): `invoke` of a method no check read
(id = "M1", way = "`invoke` of a method no check read", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M1P
export some, QK
some(x) = (Base.inferencebarrier(x > 0 ? "a" : 1) + 1; nothing)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
end
module N10_M1
using TraitWorld, ..N10_M1P
@enforce_fully_typed @trait_module
export e
e(x::Int)::Int = (invoke(some, Tuple{Any}, x); 0)
end
""",
 check = (:holds, raw"""try N10_M1.e(1); true catch; false end"""))
