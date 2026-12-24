# CB78 (chk1): `@assume` of a call that raises at every type, at an open type
(id = "CB78", way = "`@assume` of a call that raises at every type, at an open type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB78
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::K)::Int where {K}
    return @assume error(x)::Int
end
end
""",
 check = (:holds, raw"""try N_CB78.g(1); true catch; false end"""))
