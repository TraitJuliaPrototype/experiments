# CB70 (chk1): code given to `filter` compares what may be missing
(id = "CB70", way = "code given to `filter` compares what may be missing", finding = "chk1", expect = :refuse, deviation = "T-247",
 package = raw"""
module N_CB70
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(v::Vector{Union{Missing, Int}})::Vector{Union{Missing, Int}} = filter(x -> x == 1, v)
end
""",
 check = (:holds, raw"""try N_CB70.g(Union{Missing, Int}[missing]); true catch; false end"""))
