# CB71 (chk1): code given to `sort` as `by` answers types that do not compare
(id = "CB71", way = "code given to `sort` as `by` answers types that do not compare", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB71
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(v::Vector{Int})::Vector{Int} = sort(v; by = x -> x > 1 ? "a" : 1)
end
""",
 check = (:holds, raw"""try N_CB71.g([1, 2]); true catch; false end"""))
