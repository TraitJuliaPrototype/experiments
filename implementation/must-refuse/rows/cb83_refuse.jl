# CB83 (chk1): the same through the module's own function of any type
(id = "CB83", way = "the same through the module's own function of any type", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB83
using TraitWorld
@enforce_fully_typed @trait_module
export g
struct No; x::Int; end
export No
function so(v::Vector{K})::Vector{K} where {K}
    return sort(v)
end
g(v::Vector{No})::Vector{No} = so(v)
end
""",
 check = (:holds, raw"""try N_CB83.g([N_CB83.No(2), N_CB83.No(1)]); true catch; false end"""))
