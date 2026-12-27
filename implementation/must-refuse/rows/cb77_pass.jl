# CB77 (chk1): `@assume` hands a closure that raises to a plain package's function, at an open type (stage noread: what a function does that is none of the module's is not read; the assumption is the module's word, and the run says)
(id = "CB77", way = "`@assume` hands a closure that raises to a plain package's function, at an open type", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB77P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB77
using TraitWorld, ..N_CB77P
@enforce_fully_typed @trait_module
export g
function g(x::K)::Int where {K}
    return @assume two(y -> nosuch(y), x)::Int
end
end
""",
 check = (:holds, raw"""try N_CB77.g(1); false catch; true end"""))
