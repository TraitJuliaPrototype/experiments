# K45 (finding 484): a test of the sampled length by isa
(id = "K45", way = "a test of the sampled length by isa", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K45
using TraitWorld
@enforce_fully_typed @trait_module
export k45
k45(t::Tuple{Vararg{Int}})::Int = t isa Tuple{Int} ? 1 : push!(Int[], "x")[1]
end
""",
 check = (:holds, "try N9_K45.k45((1, 2)); true catch e; !(e isa MethodError) end"))
