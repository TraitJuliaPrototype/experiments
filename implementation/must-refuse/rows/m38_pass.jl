# M38 (ne10, 487): a recursion at the same types, its result unused
(id = "M38", way = "a recursion at the same types, its result unused", finding = "ne10, 487", expect = :pass,
 package = raw"""
module N10_M38
using TraitWorld
@enforce_fully_typed @trait_module
export e
p(n::Int)::Int = (n <= 0 && return 1; p(n - 1); 1)
e(x::Int)::Int = p(x)
end
""",
 check = (:holds, raw"""try N10_M38.e(3); true catch; false end"""))
