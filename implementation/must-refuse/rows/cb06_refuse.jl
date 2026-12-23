# CB6 (chk1): a generated function handed to `any`
(id = "CB6", way = "a generated function handed to `any`", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB6
using TraitWorld
@enforce_fully_typed @trait_module
export g
@generated p(x::K) where {K} = K === Int ? :(nosuch(x)) : :(true)
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB6.g([1]); true catch; false end"""))
