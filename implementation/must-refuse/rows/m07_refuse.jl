# M7 (ne10, 456): a callable struct of the module's own given to `map`, no entry of its check
(id = "M7", way = "a callable struct of the module's own given to `map`, no entry of its check", finding = "ne10, 456", expect = :refuse,
 package = raw"""
module N10_M7
using TraitWorld
@enforce_fully_typed @trait_module
export e
bad(x::Int) = push!(Int[], "x")[1]
good(x::Int)::Int = x + 1
struct Cl; end
(::Cl)(y::Int) = bad(y)
e(x::Int)::Int = (map(Cl(), [x]); 0)
end
""",
 check = (:holds, raw"""try N10_M7.e(1); true catch; false end"""))
