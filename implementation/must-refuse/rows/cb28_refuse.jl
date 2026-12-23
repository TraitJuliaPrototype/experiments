# CB28 (chk1): `iterate(v) === nothing`, the test turned
(id = "CB28", way = "`iterate(v) === nothing`, the test turned", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB28
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{K})::Union{Nothing, K} where {K}
    y = iterate(v)
    y === nothing || return nothing
    return y[1]
end
end
""",
 check = (:holds, raw"""try N_CB28.g(Int[]); true catch; false end"""))
