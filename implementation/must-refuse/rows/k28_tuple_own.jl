# K28 (finding 480): K22 with the test in an own helper
(id = "K28", way = "K22 with the test in an own helper", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K28
using TraitWorld
@enforce_fully_typed @trait_module
export k28
o(t::Tuple)::Int = length((1, t...)) > 2 ? push!(Int[], "x")[1] : 1
k28(t::Tuple{Vararg{Int}})::Int = o(t)
end
""",
 check = (:holds, "try N9_K28.k28((1, 2)); true catch e; !(e isa MethodError) end"))
