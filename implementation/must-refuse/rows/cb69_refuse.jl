# CB69 (chk1): an exported function given to `count` answers a `String` at some values
(id = "CB69", way = "an exported function given to `count` answers a `String` at some values", finding = "chk1", expect = :refuse,
 package = raw"""
module N_CB69
using TraitWorld
@enforce_fully_typed @trait_module
export g, p
p(x::Int) = x > 1 ? "a" : true
g(v::Vector{Int})::Int = count(p, v)
end
""",
 check = (:holds, raw"""try N_CB69.g([1, 2]); true catch; false end"""))
