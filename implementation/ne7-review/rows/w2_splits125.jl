# W2 (the review of ne7, 2026-12-21): a call over 125 splits (a tuple of three five-member unions), past the split rule's
# 64: "not yet"; its String splits raise a MethodError inside `push!`
(id = "W2", way = "push! of a tuple of three five-member unions (125 splits, past 64)", finding = "the review of ne7", expect = :refuse,
 package = raw"""
module R7_P2
using TraitWorld
@enforce_fully_typed @trait_module
export w2
const U5 = Union{Int8, Int16, Int32, Int64, String}
function w2(x::Int)::Int
    xs = U5[Int8(1), Int16(2), "three"]
    v = Tuple{Int, Int, Int}[]
    push!(v, (xs[1], xs[2], xs[x]))
    return length(v)
end
end
""",
 program = raw"""
module R7_ProgW2; using ..R7_P2; main(args::Vector{String}) = w2(length(args) + 3); end
""",
 check = (:holds, "try R7_P2.w2(3) == 1 catch; false end"))
