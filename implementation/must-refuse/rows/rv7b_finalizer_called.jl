# R7B (the review of ne5, 2026-12-20): R7's control: the same function called, not given to `finalizer` (an edge)
(id = "RV7B", way = "R7's control: the own function called directly", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P7B
using TraitWorld
@enforce_fully_typed @trait_module
export r7b
mutable struct Cell7B
    n::Int
end
fin7b(c::Cell7B) = (c.n = "unset"; nothing)
function r7b(x::Int)::Int
    c = Cell7B(x)
    fin7b(c)
    return c.n
end
end
""",
 program = raw"""
module R5_ProgR7B; using ..R5_P7B; main(args::Vector{String}) = r7b(length(args)); end
""",
 check = (:holds, "try R5_P7B.r7b(1); true catch; false end"))
