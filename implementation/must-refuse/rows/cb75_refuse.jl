# CB75 (chk1): `===` of the types of two open values
(id = "CB75", way = "`===` of the types of two open values", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB75
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::T, y::R)::Int where {T, R <: FloatLike}
    return typeof(x) === typeof(y) ? "a" + 1 : 1
end
end
""",
 check = (:holds, raw"""try N_CB75.g(1.0, 2.0); true catch; false end"""))
