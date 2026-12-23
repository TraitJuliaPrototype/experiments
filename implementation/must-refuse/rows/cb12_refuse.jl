# CB12 (chk1): a method of the handed function added after the module's end, outside its declaration
(id = "CB12", way = "a method of the handed function added after the module's end, outside its declaration", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB12
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x::K)::Bool where {K}
    return true
end
function g(A::Vector{K})::Bool where {K}
    return any(p, A)
end
end
""",
 after = raw"""
Core.eval(N_CB12, :(p(x::Int) = "a"))
""",
 check = (:holds, raw"""try N_CB12.g([1]); true catch; false end"""))
