# R1D (the review of ne5, 2026-12-20): R1's constant given to `isequal` with a constant: another owner's function at
# constants, Julia's own inference with concrete evaluation (`concrete_eval_eligible` reads the same predicate)
(id = "RV1D", way = "R1's constant given to isequal: evaluated at the stand-in", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P1D
using TraitWorld
@enforce_fully_typed @trait_module
export r1d
struct Tag1D
    t::Any
    n::Int
end
function r1d(x::T)::Int where {T}
    return isequal(Tag1D(T, 1), Tag1D(Int, 1)) ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR1D; using ..R5_P1D; main(args::Vector{String}) = r1d(length(args)); end
""",
 check = (:holds, "try R5_P1D.r1d(1) == 1 catch; false end"))
