# CB74 (chk1): `===` of two singletons whose types name two variables, which may be one type
(id = "CB74", way = "`===` of two singletons whose types name two variables, which may be one type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB74
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct Tag{T} end
export Tag
function g(x::T, y::R)::Int where {T, R <: FloatLike}
    return Tag{R}() === Tag{T}() ? "a" + 1 : 1
end
end
""",
 check = (:holds, raw"""try N_CB74.g(1.0, 2.0); true catch; false end"""))
