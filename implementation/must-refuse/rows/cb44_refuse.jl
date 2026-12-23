# CB44 (chk1): `@assume` of the module's own function
(id = "CB44", way = "`@assume` of the module's own function", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB44
using TraitWorld
@enforce_fully_typed @trait_module
export g
o(x) = x isa Int ? "a" : x
function g(x::K)::K where {K}
    return @assume o(x)::K
end
end
""",
 check = (:holds, raw"""try N_CB44.g(1); true catch; false end"""))
