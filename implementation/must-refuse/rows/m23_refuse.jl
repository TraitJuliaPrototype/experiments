# M23 (ne10, 487): the same through `invoke`
(id = "M23", way = "the same through `invoke`", finding = "ne10, 487", expect = :refuse,
 package = raw"""
module N10_M23
using TraitWorld
@enforce_fully_typed @trait_module
export e
w(t::Tuple{})::Int = 1
w(t::Tuple{Int})::Int = 1
w(t::Tuple{Int,Int})::Int = 1
p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : invoke(p, Tuple{Tuple,Int}, (t..., 1), n - 1); 1)
e(x::Int)::Int = p((), x)
end
""",
 check = (:holds, raw"""try N10_M23.e(9); true catch; false end"""))
