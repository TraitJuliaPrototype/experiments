# CB38 (chk1): a value known by its trait only: a function of Julia's some members have
(id = "CB38", way = "a value known by its trait only: a function of Julia's some members have", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB38
using TraitWorld
@enforce_fully_typed @trait_module
export g
g(v::Vector{IntegerLike})::Int = (bswap(v[1]); 1)
end
""",
 check = (:holds, raw"""try N_CB38.g(IntegerLike[big(1)]); true catch; false end"""))
