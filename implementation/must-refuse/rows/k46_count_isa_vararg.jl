# K46 (finding 484): K45 at a vararg
(id = "K46", way = "K45 at a vararg", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K46
using TraitWorld
@enforce_fully_typed @trait_module
export k46
k46(a::Int...)::Int = a isa Tuple{Int} ? 1 : push!(Int[], "x")[1]
end
""",
 check = (:holds, "try N9_K46.k46(1, 2); true catch e; !(e isa MethodError) end"))
