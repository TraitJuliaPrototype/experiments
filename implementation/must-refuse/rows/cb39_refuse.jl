# CB39 (chk1): a value known by its trait only, used as one member that no declaration converts it to (`IntegerLike` states `convert(Int, x)`)
(id = "CB39", way = "a value known by its trait only, used as one member", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB39
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(r::HasLength)::Int8 = length(r)
end
""",
 check = (:holds, raw"""try N_CB39.g(big(1):big(2)); true catch; false end"""))
