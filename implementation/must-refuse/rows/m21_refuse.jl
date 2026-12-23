# M21 (ne10, 487): the same through two functions
(id = "M21", way = "the same through two functions", finding = "ne10, 487", expect = :refuse,
 package = raw"""
module N10_M21
using TraitWorld
@enforce_fully_typed @trait_module
export e
w(t::Tuple{})::Int = 1
w(t::Tuple{Int})::Int = 1
w(t::Tuple{Int,Int})::Int = 1
p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : q((t..., 1), n - 1); 1)
q(t::Tuple, n::Int)::Int = (p((t..., 1), n - 1); 1)
e(x::Int)::Int = p((), x)
end
""",
 check = (:holds, raw"""try N10_M21.e(9); true catch; false end"""))
