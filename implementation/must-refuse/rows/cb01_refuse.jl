# CB1 (chk1): a function handed to `any` raises at some member
(id = "CB1", way = "a function handed to `any` raises at some member", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB1
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::Bool where {K}
    return x < x
end
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB1.g([nothing]); true catch; false end"""))
