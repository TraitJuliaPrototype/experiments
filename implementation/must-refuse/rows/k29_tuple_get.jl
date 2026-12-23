# K29 (finding 480): K22 with get past the sampled length
(id = "K29", way = "K22 with get past the sampled length", finding = "ne9's review, 480", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K29
using TraitWorld
@enforce_fully_typed @trait_module
export k29
k29(t::Tuple{Vararg{Int}})::Int = get((1, t...), 3, nothing) === nothing ? 1 : push!(Int[], "x")[1]
end
""",
 check = (:holds, "try N9_K29.k29((1, 2)); true catch e; !(e isa MethodError) end"))
