# M5 (ne10, 456): a method of Base's function reached by a value's type: `in` runs a plain package's `==`
(id = "M5", way = "a method of Base's function reached by a value's type: `in` runs a plain package's `==`", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M5P
export some, QK
some(x) = (Base.inferencebarrier(x > 0 ? "a" : 1) + 1; nothing)
struct QK; x::Int; end
Base.:(==)(a::QK, b::QK) = (some(a.x); true)
end
module N10_M5
using TraitWorld, ..N10_M5P
@enforce_fully_typed @trait_module
export e
e(v::Vector{QK}, q::QK)::Int = q in v ? 1 : 0
end
""",
 check = (:holds, raw"""try N10_M5.e([N10_M5P.QK(1)], N10_M5P.QK(1)); true catch; false end"""))
