# CB95 (chk1): a `Dict` and a `Set` of the module's own type, whose code names fields of other types
(id = "CB95", way = "a `Dict` and a `Set` of the module's own type, whose code names fields of other types", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB95
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct No; x::Int; end
export No
g(x::No)::Int = length(Dict(1 => x)) + length(Set([x]))
end
""",
 check = (:holds, raw"""try N_CB95.g(N_CB95.No(2)) == 2 || error(); true catch; false end"""))
