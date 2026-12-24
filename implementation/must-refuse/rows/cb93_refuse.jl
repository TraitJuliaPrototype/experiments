# CB93 (chk1): `@assume` of a plain package's function that raises at every type, at an open type
(id = "CB93", way = "`@assume` of a plain package's function that raises at every type, at an open type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB93F
export mk, mt, boom
mk(x) = y -> y
mt(x) = Base.inferencebarrier((y -> "a",))
boom(x) = error("a")
end
module N_CB93
using TraitWorld, ..N_CB93F
@enforce_fully_typed @trait_module
export g
function g(x::K)::Int where {K}
    return @assume boom(x)::Int
end
end
""",
 check = (:holds, raw"""try N_CB93.g(1); true catch; false end"""))
