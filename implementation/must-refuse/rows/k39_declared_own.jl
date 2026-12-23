# K39 (finding 482): K37 at constants, in an own generic helper
(id = "K39", way = "K37 at constants, in an own generic helper", finding = "ne9's review, 482", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K39
using TraitWorld
@enforce_fully_typed @trait_module
export k39
o(a::T, b::S) where {T,S} = isless(a, b)
function k39(x::Int)::Int
    o((1, "a"), (1, 2))
    return 0
end
end
""",
 program = raw"""
module N9_ProgK39; using ..N9_K39; main(args::Vector{String}) = k39(length(args)); end
""",
 check = (:holds, "try N9_K39.k39(1); true catch e; !(e isa MethodError) end"))
