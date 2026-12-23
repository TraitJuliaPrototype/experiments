# CB58 (chk1): a value known unequal to 1 may be 2
(id = "CB58", way = "a value known unequal to 1 may be 2", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB58
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{F})::Int where {F <: FloatLike}
    y = isempty(v) ? 2 : v[1]
    y === 1 && return 1
    y isa Int && return nosuch(y)
    return 1
end
end
""",
 check = (:holds, raw"""try N_CB58.g(Float64[]); true catch; false end"""))
