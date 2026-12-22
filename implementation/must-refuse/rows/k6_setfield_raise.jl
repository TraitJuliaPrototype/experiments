# K6 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): K1 with the field not read after: the function returns 0
(id = "K6", way = "K1 with the field not read after: the function returns 0", finding = "ne8-locate, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N8_K6
using TraitWorld
@enforce_fully_typed @trait_module
export k6
mutable struct Rec; n::Int; s::String; end
function k6(x::Int)::Int
    r = Rec(x, "a")
    r.n = "one"
    return 0
end
end
""",
 program = raw"""
module N8_ProgK6; using ..N8_K6; main(args::Vector{String}) = k6(length(args)); end
""",
 check = (:holds, "try N8_K6.k6(1) == 0 catch; false end"))
