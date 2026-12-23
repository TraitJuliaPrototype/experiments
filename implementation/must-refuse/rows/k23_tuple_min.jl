# K23 (finding 480): K22 with a least length
(id = "K23", way = "K22 with a least length", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K23
using TraitWorld
@enforce_fully_typed @trait_module
export k23
k23(t::Tuple{Int,Vararg{Int}})::Int = length((1, t...)) > 3 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K23.k23((1, 2, 3)); true catch e; !(e isa MethodError) end"))
