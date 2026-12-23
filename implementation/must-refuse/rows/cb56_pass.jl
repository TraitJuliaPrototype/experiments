# CB56 (chk1): `@assume` of a plain package's call at an open value
(id = "CB56", way = "`@assume` of a plain package's call at an open value", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB56P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB56
using TraitWorld, ..N_CB56P
@enforce_fully_typed @trait_module
export g
function g(x::K)::K where {K}
    return @assume h(x)::K
end
end
""",
 check = (:holds, raw"""try N_CB56.g(2.0); true catch; false end"""))
