# M22 (ne10, 487): the same through a struct's parameter
(id = "M22", way = "the same through a struct's parameter", finding = "ne10, 487", expect = :refuse,
 package = raw"""
module N10_M22
using TraitWorld
@enforce_fully_typed @trait_module
export e
struct B{T}; x::T; end
w(t::B{Int})::Int = 1
w(t::B{B{Int}})::Int = 1
w(t::B{B{B{Int}}})::Int = 1
p(t::B, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p(B(t), n - 1); 1)
e(x::Int)::Int = p(B(1), x)
end
""",
 check = (:holds, raw"""try N10_M22.e(9); true catch; false end"""))
