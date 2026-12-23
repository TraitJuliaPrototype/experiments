# K26 (finding 480): K22 with an alias of the tuple type
(id = "K26", way = "K22 with an alias of the tuple type", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K26
using TraitWorld
@enforce_fully_typed @trait_module
export k26
const Ints = Tuple{Vararg{Int}}
k26(t::Ints)::Int = length((1, t...)) > 2 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K26.k26((1, 2)); true catch e; !(e isa MethodError) end"))
