# CB7 (chk1): a function handed to `any` that asks its type's size
(id = "CB7", way = "a function handed to `any` that asks its type's size", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB7
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::Bool where {K}
    return isbitstype(K) ? nosuch(x) : true
end
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB7.g([1]); true catch; false end"""))
