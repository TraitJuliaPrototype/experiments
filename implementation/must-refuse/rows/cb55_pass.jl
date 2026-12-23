# CB55 (chk1): `Int` of a length known by its trait only
(id = "CB55", way = "`Int` of a length known by its trait only", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB55
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(r::HasLength)::Int = Int(length(r))
end
""",
 check = (:holds, raw"""try N_CB55.g([1]); true catch; false end"""))
