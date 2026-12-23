# K48 (finding 484): a generated function's body, made for one element
(id = "K48", way = "a generated function's body, made for one element", finding = "ne9's review, 484", expect = :refuse, deviation = "484",
 package = raw"""
module N9_K48
using TraitWorld
@enforce_fully_typed @trait_module
export k48
@generated k48(a::Int...) = length(a) > 1 ? :(push!(Int[], "x")[1]) : 1
end
""",
 check = (:holds, "try N9_K48.k48(1, 2); true catch e; !(e isa MethodError) end"))
