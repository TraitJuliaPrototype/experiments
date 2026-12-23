# CB43 (chk1): `@assume` of a plain package's call given a function that raises
(id = "CB43", way = "`@assume` of a plain package's call given a function that raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB43P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB43
using TraitWorld, ..N_CB43P
@enforce_fully_typed @trait_module
export g
p(x::Int)::Bool = nosuch(x)
g(x::Int)::Bool = @assume two(p, x)::Bool
end
""",
 check = (:holds, raw"""try N_CB43.g(1); true catch; false end"""))
