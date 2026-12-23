# K38 (finding 482): K37 with a union written: one split raises
(id = "K38", way = "K37 with a union written: one split raises", finding = "ne9's review, 482", expect = :refuse, deviation = "T-215",
 package = raw"""
module N9_K38
using TraitWorld
@enforce_fully_typed @trait_module
export k38
function k38(x::Int)::Int
    y = x > 0 ? "a" : 1; isless((y,), (1,))
    return 0
end
end
""",
 program = raw"""
module N9_ProgK38; using ..N9_K38; main(args::Vector{String}) = k38(length(args)); end
""",
 check = (:holds, "try N9_K38.k38(1); true catch e; !(e isa MethodError) end"))
