# CB4 (chk1): a function handed to `any` returns no `Bool` at one member
(id = "CB4", way = "a function handed to `any` returns no `Bool` at one member", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB4
using TraitWorld
@enforce_fully_typed @trait_module
export g
p(x::K) where {K} = false
p(x::Int) = 1
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB4.g([1]); true catch; false end"""))
