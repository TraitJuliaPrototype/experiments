# K24 (finding 480): K22 with the length in a variable's bound
(id = "K24", way = "K22 with the length in a variable's bound", finding = "ne9's review, 480", expect = :refuse,
 package = raw"""
module N9_K24
using TraitWorld
@enforce_fully_typed @trait_module
export k24
k24(t::T) where {T<:Tuple{Vararg{Int}}} = length((1, t...)) > 2 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K24.k24((1, 2)); true catch e; !(e isa MethodError) end"))
