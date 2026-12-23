# CB9 (chk1): a closure over an open value kept in a global
(id = "CB9", way = "a closure over an open value kept in a global", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB9
using TraitWorld
@enforce_fully_typed @trait_module
export g
const HK = Any[]
function g(x::K)::Int where {K}
    return (push!(HK, () -> nosuch(x)); 1)
end
end
""",
 check = (:holds, raw"""try N_CB9.g(1); N_CB9.HK[1](); true catch; false end"""))
