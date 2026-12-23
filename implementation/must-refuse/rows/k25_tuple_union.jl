# K25 (finding 480): K22 with the tuple in a union
(id = "K25", way = "K22 with the tuple in a union", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K25
using TraitWorld
@enforce_fully_typed @trait_module
export k25
k25(t::Union{Nothing,Tuple{Vararg{Int}}})::Int = t === nothing ? 1 : length((1, t...)) > 2 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K25.k25((1, 2)); true catch e; !(e isa MethodError) end"))
