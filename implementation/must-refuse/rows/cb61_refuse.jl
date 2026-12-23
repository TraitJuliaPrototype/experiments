# CB61 (chk1): a function handed to `any`: the second of its methods raises
(id = "CB61", way = "a function handed to `any`: the second of its methods raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB61
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::Bool where {K}
    return nosuch(x)
end
p(x::String)::Bool = true
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB61.g([1]); true catch; false end"""))
