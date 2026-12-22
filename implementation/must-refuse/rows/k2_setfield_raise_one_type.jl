# K2 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): K1 with fields of one type
(id = "K2", way = "K1 with fields of one type", finding = "ne8-locate, 380", expect = :refuse,
 package = raw"""
module N8_K2
using TraitWorld
@enforce_fully_typed @trait_module
export k2
mutable struct Rec; n::Int; s::Int; end
function k2(x::Int)::Int
    r = Rec(x, 2)
    r.n = "one"
    return r.n
end
end
""",
 program = raw"""
module N8_ProgK2; using ..N8_K2; main(args::Vector{String}) = k2(length(args)); end
""",
 check = (:holds, "try N8_K2.k2(1) == 0 catch; false end"))
