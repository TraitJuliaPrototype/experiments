# R7D (the review of ne5, 2026-12-20): R7 through the builtin `Core.finalizer` (no `Base.finalizer` in between): Julia's
# transfer function infers the module's function and records no edge (`FinalizerInfo`); the verdict reads a frame's
# notes only through the edges, so the frame's fault (a call no method takes) is not read
(id = "RV7D", way = "an own function given to Core.finalizer: its frame's fault not reached by an edge", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P7D
using TraitWorld
@enforce_fully_typed @trait_module
export r7d
mutable struct Cell7D
    n::Int
end
fin7d(c::Cell7D) = (c.n + "one"; nothing)
function r7d(x::Int)::Int
    c = Cell7D(x)
    Core.finalizer(fin7d, c)
    return c.n
end
end
""",
 program = raw"""
module R5_ProgR7D; using ..R5_P7D; main(args::Vector{String}) = r7d(length(args)); end
""",
 check = (:holds, "try R5_P7D.fin7d(R5_P7D.Cell7D(1)); true catch; false end"))
