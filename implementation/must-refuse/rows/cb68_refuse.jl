# CB68 (chk1): code given to `any` answers an `Int`, at an open type
(id = "CB68", way = "code given to `any` answers an `Int`, at an open type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB68
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{K})::Bool where {K}
    return any(x -> 1, v)
end
end
""",
 check = (:holds, raw"""try N_CB68.g(["a"]); true catch; false end"""))
