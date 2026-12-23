# CB31 (chk1): a pair taken apart, the wrong place returned
(id = "CB31", way = "a pair taken apart, the wrong place returned", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB31
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(p::Pair{K, V})::V where {K, V}
    return ((a, b) = p; a)
end
end
""",
 check = (:holds, raw"""try N_CB31.g(1 => "a"); true catch; false end"""))
