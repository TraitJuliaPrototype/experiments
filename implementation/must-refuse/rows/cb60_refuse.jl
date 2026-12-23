# CB60 (chk1): `@assume` at a field of type Any beside an open value
(id = "CB60", way = "`@assume` at a field of type Any beside an open value", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB60
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct Bx; v::Any; end
export Bx
function g(b::Bx, x::K)::K where {K}
    return @assume Base.sum(x, b.v)::K
end
end
""",
 check = (:holds, raw"""try N_CB60.g(N_CB60.Bx("a"), 1); true catch; false end"""))
