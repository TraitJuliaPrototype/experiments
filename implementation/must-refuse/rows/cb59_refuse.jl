# CB59 (chk1): `@assume` at a field of type Any
(id = "CB59", way = "`@assume` at a field of type Any", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB59P
export h, two, of
h(x) = x isa Int ? "a" : x
two(f, x) = f(x)
of(x::Int) = 1
end
module N_CB59
using TraitWorld, ..N_CB59P
@enforce_fully_typed @trait_module
export g
struct Bx; v::Any; end
export Bx
g(b::Bx)::Int = @assume of(b.v)::Int
end
""",
 check = (:holds, raw"""try N_CB59.g(N_CB59.Bx("a")); true catch; false end"""))
