# K43 (finding 484): a method of the module's own that takes the sampled length only
(id = "K43", way = "a method of the module's own that takes the sampled length only", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K43
using TraitWorld
@enforce_fully_typed @trait_module
export k43
o(t::Tuple{Int})::Int = t[1]
k43(t::Tuple{Vararg{Int}})::Int = o(t)
end
""",
 check = (:holds, "try N9_K43.k43((1, 2)); true catch e; !(e isa MethodError) end"))
