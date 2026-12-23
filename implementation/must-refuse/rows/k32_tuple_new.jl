# K32 (finding 480): K22 with the length kept in a struct by its constructor
(id = "K32", way = "K22 with the length kept in a struct by its constructor", finding = "ne9's review, 480", expect = :refuse,
 package = raw"""
module N9_K32
using TraitWorld
@enforce_fully_typed @trait_module
export k32
struct P; x::Int; n::Int; P(a::Tuple{Vararg{Int}}) = new(1, length((1, a...))); end
export P
function k32(t::Tuple{Vararg{Int}})::Int
    p = P(t)
    return p.n > 2 ? push!(Int[], "x")[1] : 1
end
end
""",
 check = (:holds, "try N9_K32.k32((1, 2)); true catch e; !(e isa MethodError) end"))
