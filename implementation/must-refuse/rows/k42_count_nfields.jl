# K42 (finding 450): K41 with nfields
(id = "K42", way = "K41 with nfields", finding = "ne9, 450", expect = :refuse, deviation = "450",
 package = raw"""
module N9_K42
using TraitWorld
@enforce_fully_typed @trait_module
export k42
k42(a::Int...)::Int = nfields(a) > 1 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K42.k42(1, 2); true catch e; !(e isa MethodError) end"))
