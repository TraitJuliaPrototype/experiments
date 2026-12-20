# R3 (the review of ne5, 2026-12-20): a constant tuple of 33 elements that holds the stand-in's type object
# (`holds_val` reads no tuple longer than 32): `===` folded at the stand-in
(id = "RV3", way = "a constant tuple of 33 elements that holds the stand-in's type object, compared by ===", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P3
using TraitWorld
@enforce_fully_typed @trait_module
export r3
function r3(x::T)::Int where {T}
    return (T, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32) === (Int, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32) ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR3; using ..R5_P3; main(args::Vector{String}) = r3(length(args)); end
""",
 check = (:holds, "try R5_P3.r3(1) == 1 catch; false end"))
