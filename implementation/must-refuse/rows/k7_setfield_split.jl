# K7 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): K6 with a union written: one split raises
(id = "K7", way = "K6 with a union written: one split raises", finding = "ne8-locate, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N8_K7
using TraitWorld
@enforce_fully_typed @trait_module
export k7
mutable struct Rec; n::Int; s::String; end
function k7(x::Int)::Int
    r = Rec(x, "a")
    y = x > 0 ? "one" : x
    r.n = y
    return 0
end
end
""",
 program = raw"""
module N8_ProgK7; using ..N8_K7; main(args::Vector{String}) = k7(length(args) + 1); end
""",
 check = (:holds, "try N8_K7.k7(1) == 0 catch; false end"))
