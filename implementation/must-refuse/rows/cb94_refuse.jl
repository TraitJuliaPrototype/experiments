# CB94 (chk1): `sum` of the module's own type with a parameter, which has no `+` at any
(id = "CB94", way = "`sum` of the module's own type with a parameter, which has no `+` at any", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB94
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct El{A}; x::A; end
export El
function g(v::Vector{El{K}})::El{K} where {K}
    return sum(v)
end
end
""",
 check = (:holds, raw"""try N_CB94.g([N_CB94.El(1), N_CB94.El(2)]); true catch; false end"""))
