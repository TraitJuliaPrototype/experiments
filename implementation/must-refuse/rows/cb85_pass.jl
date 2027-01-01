# CB85 (chk1): the same, the bound states the order (stage noread: at no bound `sort` is refused where it is written, whatever the type at a call has)
(id = "CB85", way = "the same, the bound states the order", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB85S
using TraitWorld
@enforce_fully_typed @trait_module
export so
function so(v::Vector{K})::Vector{K} where {K<:Comparable}
    return sort(v)
end
end
module N_CB85
using TraitWorld, ..N_CB85S
@enforce_fully_typed @trait_module
export g
struct No; x::Int; end
export No
Base.isless(a::No, b::No)::Bool = a.x < b.x
@implement Comparable No
g(v::Vector{No})::Vector{No} = so(v)
end
""",
 check = (:holds, raw"""try N_CB85.g([N_CB85.No(2), N_CB85.No(1)]); true catch; false end"""))
