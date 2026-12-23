# CB54 (chk1): `sort` and `sort!` by an order that is given
(id = "CB54", way = "`sort` and `sort!` by an order that is given", finding = "chk1", expect = :pass, deviation = "T-247",
 package = raw"""
module N_CB54
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(x::Vector{T}, f::Callable{Tuple{T, T}, Bool})::Vector{T} where {T}
    return sort!(sort(x; lt = f); lt = f)
end
end
""",
 check = (:holds, raw"""try N_CB54.g([1, 2], isless); true catch; false end"""))
