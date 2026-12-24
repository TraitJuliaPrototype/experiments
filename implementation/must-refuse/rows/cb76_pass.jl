# CB76 (chk1): two singletons whose types name two variables, both branches right
(id = "CB76", way = "two singletons whose types name two variables, both branches right", finding = "chk1", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CB76
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct Tag{T} end
export Tag
function g(x::T, y::R)::Int where {T, R <: FloatLike}
    return Tag{R}() === Tag{T}() ? 2 : 1
end
end
""",
 check = (:holds, raw"""try N_CB76.g(1.0, 2.0) == 2 || error(); true catch; false end"""))
