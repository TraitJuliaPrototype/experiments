# R7 (the review of ne5, 2026-12-20): the module's own function given to `finalizer`: Julia's transfer function infers
# it and records no edge (`FinalizerInfo`), and the verdict reads a frame's notes only through the edges
(id = "RV7", way = "an own function given to finalizer: its frame inferred, no edge, its fault not read", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P7
using TraitWorld
@enforce_fully_typed @trait_module
export r7
mutable struct Cell7
    n::Int
end
fin7(c::Cell7) = (c.n = "unset"; nothing)
function r7(x::Int)::Int
    c = Cell7(x)
    finalizer(fin7, c)
    return c.n
end
end
""",
 program = raw"""
module R5_ProgR7; using ..R5_P7; main(args::Vector{String}) = r7(length(args)); end
""",
 check = (:holds, "try R5_P7.fin7(R5_P7.Cell7(1)); true catch; false end"))
