# CB72 (chk1): code given to `sort` as `by` answers one of two types that compare
(id = "CB72", way = "code given to `sort` as `by` answers one of two types that compare", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB72
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(v::Vector{Int})::Vector{Int} = sort(v; by = x -> x > 1 ? x : 0.5)
end
""",
 check = (:holds, raw"""try N_CB72.g([2, 1]); true catch; false end"""))
