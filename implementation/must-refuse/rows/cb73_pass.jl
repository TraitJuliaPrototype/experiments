# CB73 (chk1): code given to `filter` and `count` answers a `Bool` at every branch
(id = "CB73", way = "code given to `filter` and `count` answers a `Bool` at every branch", finding = "chk1", expect = :pass,
 package = raw"""
module N_CB73
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(v::Vector{Int})::Int = count(x -> x > 1 ? true : x < 0, filter(x -> x > 1 ? isodd(x) : true, v))
end
""",
 check = (:holds, raw"""try N_CB73.g([2, 1]); true catch; false end"""))
