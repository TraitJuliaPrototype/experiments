# CB45 (chk1): `@assume` of a call that has a method at no type
(id = "CB45", way = "`@assume` of a call that has a method at no type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB45
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::K)::K where {K}
    return @assume Base.sum(x, x, x, x, x)::K
end
end
""",
 check = (:holds, raw"""try N_CB45.g(1); true catch; false end"""))
