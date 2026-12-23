# CB3 (chk1): a function handed to `any`: its method at one member raises
(id = "CB3", way = "a function handed to `any`: its method at one member raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB3
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::Bool where {K}
    return true
end
p(x::String)::Bool = nosuch(x)
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 check = (:holds, raw"""try N_CB3.g(["a"]); true catch; false end"""))
