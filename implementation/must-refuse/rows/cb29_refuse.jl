# CB29 (chk1): `iterate(v) === nothing`, and then an element that may be nothing
(id = "CB29", way = "`iterate(v) === nothing`, and then an element that may be nothing", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB29
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{K})::Int where {K}
    y = iterate(v)
    y === nothing && return 1
    y[1] === nothing && return nosuch(y)
    return 1
end
end
""",
 check = (:holds, raw"""try N_CB29.g([nothing]); true catch; false end"""))
