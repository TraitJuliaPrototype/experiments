# M39 (ne10, 487): a mutual recursion at the same types
(id = "M39", way = "a mutual recursion at the same types", finding = "ne10, 487", expect = :pass,
 package = raw"""
module N10_M39
using TraitWorld
@enforce_fully_typed @trait_module
export e
p(n::Int)::Int = (n <= 0 && return 1; q(n - 1); 1)
q(n::Int)::Int = (n <= 0 && return 1; p(n - 1); 1)
e(x::Int)::Int = p(x)
end
""",
 check = (:holds, raw"""try N10_M39.e(3); true catch; false end"""))
