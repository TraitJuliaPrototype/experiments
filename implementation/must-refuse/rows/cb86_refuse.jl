# CB86 (chk1): `sort` of an open type, whose report names `isless` (stage noread: refused; its report was a note)
(id = "CB86", way = "`sort` of an open type, whose report names `isless`", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB86
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(v::Vector{K})::Vector{K} where {K}
    return sort(v)
end
end
""",
 check = (:holds, raw"""try N_CB86.g([2, 1]); true catch; false end"""))
