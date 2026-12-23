# K47 (finding 484): a test for no argument at all
(id = "K47", way = "a test for no argument at all", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K47
using TraitWorld
@enforce_fully_typed @trait_module
export k47
k47(a::Int...)::Int = a === () ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K47.k47(); true catch e; !(e isa MethodError) end"))
