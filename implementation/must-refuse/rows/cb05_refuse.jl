# CB5 (chk1): a function handed to `map`, whose declaration does not name the elements' type
(id = "CB5", way = "a function handed to `map`, whose declaration does not name the elements' type", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB5
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::K where {K <: Arithmetic}
    return x
end
function g(A::Vector{K})::Int where {K}
    return (map(p, A); 1)
end
end
""",
 check = (:holds, raw"""try N_CB5.g(["a"]); true catch; false end"""))
