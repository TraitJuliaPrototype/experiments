# K49 (finding 484): K48 at a tuple argument
(id = "K49", way = "K48 at a tuple argument", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K49
using TraitWorld
@enforce_fully_typed @trait_module
export k49
@generated k49(t::Tuple{Vararg{Int}}) = length(t.parameters) > 1 ? :(push!(Int[], "x")[1]) : 1
end
""",
 check = (:holds, "try N9_K49.k49((1, 2)); true catch e; !(e isa MethodError) end"))
