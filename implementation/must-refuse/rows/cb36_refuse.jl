# CB36 (chk1): Z6's closure given to `sprint`, where the method it calls at one member raises
(id = "CB36", way = "Z6's closure given to `sprint`, where the method it calls at one member raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB36
using TraitWorld
@enforce_fully_typed @trait_module
export g
helper(x) = "any"
helper(x::Int) = nosuch(x)
function g(x::T)::String where {T}
    return sprint(io -> print(io, helper(x)))
end
end
""",
 check = (:holds, raw"""try N_CB36.g(1); true catch; false end"""))
