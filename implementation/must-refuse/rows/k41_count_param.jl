# K41 (finding 450): an entry read at one length: a test of the length as a parameter
(id = "K41", way = "an entry read at one length: a test of the length as a parameter", finding = "ne9, 450", expect = :refuse, deviation = "450",
 package = raw"""
module N9_K41
using TraitWorld
@enforce_fully_typed @trait_module
export k41
k41(a::NTuple{N,Int}) where {N} = N > 1 ? push!(Int[], "x")[1] : 1
end
""",
 check = (:holds, "try N9_K41.k41((1, 2)); true catch e; !(e isa MethodError) end"))
