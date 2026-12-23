# K1 (findings 380, 355: another owner's call typed at the constants its caller knows; from ../../ne8-locate/rows): a field written at a type its declared type cannot take, fields of two types: s.n = a String
(id = "K1", way = "a field written at a type its declared type cannot take, fields of two types: s.n = a String", finding = "ne8-locate, 380", expect = :refuse, deviation = "T-215",
 package = raw"""
module N8_K1
using TraitWorld
@enforce_fully_typed @trait_module
export k1
mutable struct Rec; n::Int; s::String; end
function k1(x::Int)::Int
    r = Rec(x, "a")
    r.n = "one"
    return r.n
end
end
""",
 program = raw"""
module N8_ProgK1; using ..N8_K1; main(args::Vector{String}) = k1(length(args)); end
""",
 check = (:holds, "try N8_K1.k1(1) == 0 catch; false end"))
