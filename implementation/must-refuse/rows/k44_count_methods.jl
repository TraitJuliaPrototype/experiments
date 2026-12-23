# K44 (finding 484): methods of the module's own by length: the sampled one is read
(id = "K44", way = "methods of the module's own by length: the sampled one is read", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K44
using TraitWorld
@enforce_fully_typed @trait_module
export k44
o(t::Tuple{})::Int = 0
o(t::Tuple{Int})::Int = t[1]
o(t::Tuple{Int,Int,Vararg{Int}})::Int = push!(Int[], "x")[1]
k44(t::Tuple{Vararg{Int}})::Int = o(t)
end
""",
 check = (:holds, "try N9_K44.k44((1, 2)); true catch e; !(e isa MethodError) end"))
