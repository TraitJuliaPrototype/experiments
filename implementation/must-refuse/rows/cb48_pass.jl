# CB48 (chk1): a closure over an open value handed to `all`
(id = "CB48", way = "a closure over an open value handed to `all`", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB48
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(A::Vector{K}, k::K)::Bool where {K}
    return all(y -> y === k, A)
end
end
""",
 check = (:holds, raw"""try N_CB48.g([1], 1); true catch; false end"""))
