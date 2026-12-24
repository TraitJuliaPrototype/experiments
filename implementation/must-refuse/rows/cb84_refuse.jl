# CB84 (chk1): the same through another package's function of any type, whose check passed
(id = "CB84", way = "the same through another package's function of any type, whose check passed", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB84S
using TraitWorld
@enforce_fully_typed @trait_module
export so
function so(v::Vector{K})::Vector{K} where {K}
    return sort(v)
end
end
module N_CB84
using TraitWorld, ..N_CB84S
@enforce_fully_typed @trait_module
export g
struct No; x::Int; end
export No
g(v::Vector{No})::Vector{No} = so(v)
end
""",
 check = (:holds, raw"""try N_CB84.g([N_CB84.No(2), N_CB84.No(1)]); true catch; false end"""))
