# CB66 (chk1): the same, two functions that call each other
(id = "CB66", way = "the same, two functions that call each other", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB66
using TraitWorld
@enforce_fully_typed @trait_module
export g
mutable struct Rc; n::Int; s::String; end
o(r::Rc, s::Symbol, n::Int) = n == 0 ? setproperty!(r, s, "one") : q(r, s, n - 1)
q(r::Rc, s::Symbol, n::Int) = o(r, s, n)
g(x::Int)::Int = (o(Rc(1, "a"), :n, 3); 0)
end
""",
 check = (:holds, raw"""try N_CB66.g(1); true catch; false end"""))
