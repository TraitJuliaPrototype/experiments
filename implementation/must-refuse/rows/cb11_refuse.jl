# CB11 (chk1): a function that is no entry, handed to `any` at concrete types, raises
(id = "CB11", way = "a function that is no entry, handed to `any` at concrete types, raises", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB11
using TraitWorld
@enforce_fully_typed @trait_module
export g
function p(x)
    return nosuch(x)
end
g(A::Vector{Int})::Bool = any(p, A)
end
""",
 check = (:holds, raw"""try N_CB11.g([1]); true catch; false end"""))
