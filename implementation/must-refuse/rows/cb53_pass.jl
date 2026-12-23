# CB53 (chk1): `T[]` and `T[x]`, for which Julia has a method at `Any`
(id = "CB53", way = "`T[]` and `T[x]`, for which Julia has a method at `Any`", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB53
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{T})::Vector{T} where {T}
    out = T[]
    for x in v
        append!(out, T[x])
    end
    return out
end
end
""",
 check = (:holds, raw"""try N_CB53.g([1]); true catch; false end"""))
