# CD17 (chk2): a type test at a variable's own type
(id = "CD17", way = "a type test at a variable's own type", finding = "chk2", expect = :pass,
 package = raw"""
module N_CD17
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::T, y::FloatLike)::Int where {T <: FloatLike}
    return y isa T ? 1 : 2
end
end
""",
 check = (:holds, raw"""try N_CD17.g(1.0, 1.0) == 1 || error(); true catch; false end"""))
