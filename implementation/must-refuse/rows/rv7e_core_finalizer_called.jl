# R7E (the review of ne5, 2026-12-20): R7D's control: the same function called (an edge)
(id = "RV7E", way = "R7D's control: the own function called directly", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P7E
using TraitWorld
@enforce_fully_typed @trait_module
export r7e
mutable struct Cell7E
    n::Int
end
fin7e(c::Cell7E) = (c.n + "one"; nothing)
function r7e(x::Int)::Int
    c = Cell7E(x)
    fin7e(c)
    return c.n
end
end
""",
 program = raw"""
module R5_ProgR7E; using ..R5_P7E; main(args::Vector{String}) = r7e(length(args)); end
""",
 check = (:holds, "try R5_P7E.r7e(1); true catch; false end"))
