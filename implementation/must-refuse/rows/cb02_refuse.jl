# CB2 (chk1): a function handed to `any` has no method at some member
(id = "CB2", way = "a function handed to `any` has no method at some member", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB2
using TraitWorld
@enforce_fully_typed @trait_module
export g
p(x::Int)::Bool = true
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB2.g(["a"]); true catch; false end"""))
