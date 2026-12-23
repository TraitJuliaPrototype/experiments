# K37 (finding 482): K36 at tuples: isless of a String and an Int inside
(id = "K37", way = "K36 at tuples: isless of a String and an Int inside", finding = "ne9's review, 482", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K37
using TraitWorld
@enforce_fully_typed @trait_module
export k37
function k37(x::Int)::Int
    isless((string(x),), (x,))
    return 0
end
end
""",
 program = raw"""
module N9_ProgK37; using ..N9_K37; main(args::Vector{String}) = k37(length(args)); end
""",
 check = (:holds, "try N9_K37.k37(1); true catch e; !(e isa MethodError) end"))
