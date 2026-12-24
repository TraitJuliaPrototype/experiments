# CB64 (chk1): a recursion of the module's own that ends, at its last constant, in a field's setting that raises
(id = "CB64", way = "a recursion of the module's own that ends, at its last constant, in a field's setting that raises", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB64
using TraitWorld
@enforce_fully_typed @trait_module
export g
mutable struct Rc; n::Int; s::String; end
o(r::Rc, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, "one"); nothing) : o(r, s, n - 1)
g(x::Int)::Int = (o(Rc(1, "a"), :n, 5); 0)
end
""",
 check = (:holds, raw"""try N_CB64.g(1); true catch; false end"""))
