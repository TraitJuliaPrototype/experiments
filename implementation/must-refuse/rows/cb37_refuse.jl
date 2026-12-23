# CB37 (chk1): a value known by its trait only: a function of the module's some members have
(id = "CB37", way = "a value known by its trait only: a function of the module's some members have", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB37N
using TraitWorld
@declare n(x::Any)::IntegerLike
n(x::Any) = 3
end
module N_CB37
using TraitWorld, ..N_CB37N
@enforce_fully_typed @trait_module
export g
nosuch1(x::Int)::Int = x
function g(x::K)::Int where {K}
    return nosuch1(N_CB37N.n(x))
end
end
""",
 check = (:holds, raw"""try N_CB37.nosuch1(0x1); true catch; false end"""))
