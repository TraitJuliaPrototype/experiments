# CB46 (chk1): `@assume` where the result is used as another type
(id = "CB46", way = "`@assume` where the result is used as another type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB46P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB46
using TraitWorld, ..N_CB46P
@enforce_fully_typed @trait_module
export g
function g(x::K)::String where {K}
    return @assume h(x)::K
end
end
""",
 check = (:holds, raw"""try N_CB46.g(2.0); true catch; false end"""))
