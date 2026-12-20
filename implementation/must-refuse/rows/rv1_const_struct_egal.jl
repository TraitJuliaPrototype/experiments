# R1 (the review of ne5, 2026-12-20): a constant of the module's own struct that holds the stand-in's type object,
# compared by `===` (`holds` reads a constant's type, not its fields: Julia folds the test at the stand-in)
(id = "RV1", way = "a constant struct that holds the stand-in's type object, compared by ===", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P1
using TraitWorld
@enforce_fully_typed @trait_module
export r1
struct Tag1
    t::Any
    n::Int
end
function r1(x::T)::Int where {T}
    return Tag1(T, 1) === Tag1(Int, 1) ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR1; using ..R5_P1; main(args::Vector{String}) = r1(length(args)); end
""",
 check = (:holds, "try R5_P1.r1(1) == 1 catch; false end"))
