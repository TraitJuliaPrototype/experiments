# CB8 (chk1): a closure handed to `map` whose result is not the declared one
(id = "CB8", way = "a closure handed to `map` whose result is not the declared one", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB8
using TraitWorld
@enforce_fully_typed @trait_module
export g
function g(A::Vector{K})::Vector{K} where {K}
    return map(x -> 1, A)
end
end
""",
 check = (:holds, raw"""try N_CB8.g(["a"]); true catch; false end"""))
