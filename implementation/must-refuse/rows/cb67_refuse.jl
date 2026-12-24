# CB67 (chk1): code given to `filter` answers an `Int` at some values, at concrete types
(id = "CB67", way = "code given to `filter` answers an `Int` at some values, at concrete types", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB67
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(v::Vector{Int})::Vector{Int} = filter(x -> x > 1 ? true : 1, v)
end
""",
 check = (:holds, raw"""try N_CB67.g([1]); true catch; false end"""))
