# K27 (finding 480): K22 with the tuple inside a tuple
(id = "K27", way = "K22 with the tuple inside a tuple", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K27
using TraitWorld
@enforce_fully_typed @trait_module
export k27
k27(t::Tuple{Int,Tuple{Vararg{Int}}})::Int = length((1, t[2]...)) > 2 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K27.k27((1, (1, 2))); true catch e; !(e isa MethodError) end"))
