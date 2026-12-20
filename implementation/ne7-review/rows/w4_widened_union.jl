# W4 (the review of ne7, 2026-12-21): a four-member union that Julia's inference widens (past its union limit) before
# the call: `push!(v::Vector{Int}, y)` at the widened type is settled at one method and typed by Julia's result there;
# no union is left to split, and the String value raises a MethodError inside `push!`
(id = "W4", way = "push! at a value Julia widened from a four-member union (Int, Float64, Char, String)", finding = "the review of ne7", expect = :refuse,
 package = raw"""
module R7_P4
using TraitWorld
@enforce_fully_typed @trait_module
export w4
function w4(x::Int)::Int
    y = x == 1 ? "one" : x == 2 ? 2.0 : x == 3 ? 'c' : x
    v = Int[]
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module R7_ProgW4; using ..R7_P4; main(args::Vector{String}) = w4(length(args) + 1); end
""",
 check = (:holds, "try R7_P4.w4(1) == 1 catch; false end"))
