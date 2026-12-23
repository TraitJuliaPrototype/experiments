# CB35 (chk1): `sort!` by an order that raises
(id = "CB35", way = "`sort!` by an order that raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB35
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K, y::K)::Bool where {K}
    return nosuch(x)
end
function g(A::Vector{K})::Vector{K} where {K}
    return sort!(A; lt = p)
end
end
""",
 check = (:holds, raw"""try N_CB35.g([1, 2]); true catch; false end"""))
