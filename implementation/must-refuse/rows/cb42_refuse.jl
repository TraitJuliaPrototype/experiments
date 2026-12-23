# CB42 (chk1): `@assume` of a call given a function that raises
(id = "CB42", way = "`@assume` of a call given a function that raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB42
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::Bool where {K}
    return nosuch(x)
end
function g(v::Vector{K})::Vector{Bool} where {K}
    return @assume map(p, v)::Vector{Bool}
end
end
""",
 check = (:holds, raw"""try N_CB42.g([1]); true catch; false end"""))
