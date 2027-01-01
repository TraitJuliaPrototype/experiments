# CB93 (chk1): `@assume` of a plain package's function that raises at every type, at an open type (stage noread: what a function does that is none of the module's is not read; the assumption is the module's word, and the run says)
(id = "CB93", way = "`@assume` of a plain package's function that raises at every type, at an open type", finding = "chk1", expect = :pass,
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
 check = (:holds, raw"""try N_CB93.g(1); false catch; true end"""))
