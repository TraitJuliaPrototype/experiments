# R5 (the review of ne5, 2026-12-20): an own keyword callee with @nospecialize, given the open value as a keyword
(id = "RV5", way = "an own keyword callee with @nospecialize, the open value as its keyword", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P5
using TraitWorld
@enforce_fully_typed @trait_module
export r5
g5(; @nospecialize(k)) = k isa Int ? "an int" : 1
function r5(x::T)::Int where {T}
    return g5(; k = x)
end
end
""",
 program = raw"""
module R5_ProgR5; using ..R5_P5; main(args::Vector{String}) = r5(length(args)); end
""",
 check = (:holds, "try R5_P5.r5(1) == 1 catch; false end"))
