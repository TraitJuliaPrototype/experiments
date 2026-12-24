# CB65 (chk1): the same, the function's result undeclared
(id = "CB65", way = "the same, the function's result undeclared", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB65
using TraitWorld
@enforce_fully_typed @trait_module
export g
mutable struct Rc; n::Int; s::String; end
o(r::Rc, s::Symbol, n::Int) = n == 0 ? setproperty!(r, s, "one") : o(r, s, n - 1)
g(x::Int)::Int = (o(Rc(1, "a"), :n, 3); 0)
end
""",
 check = (:holds, raw"""try N_CB65.g(1); true catch; false end"""))
