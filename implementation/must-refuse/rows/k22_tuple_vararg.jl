# K22 (finding 480): a tuple argument of any length: what a constant makes of the sampled length holds at that length only
(id = "K22", way = "a tuple argument of any length: what a constant makes of the sampled length holds at that length only", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K22
using TraitWorld
@enforce_fully_typed @trait_module
export k22
k22(t::Tuple{Vararg{Int}})::Int = length((1, t...)) > 2 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K22.k22((1, 2)); true catch e; !(e isa MethodError) end"))
