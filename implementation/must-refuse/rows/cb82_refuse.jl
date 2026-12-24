# CB82 (chk1): `sort` of the module's own type, which has no `isless`
(id = "CB82", way = "`sort` of the module's own type, which has no `isless`", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB82
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct No; x::Int; end
export No
g(v::Vector{No})::Vector{No} = sort(v)
end
""",
 check = (:holds, raw"""try N_CB82.g([N_CB82.No(2), N_CB82.No(1)]); true catch; false end"""))
