# R1C (the review of ne5, 2026-12-20): R1's constant given to another owner's function at constants (Julia's own
# inference, concrete evaluation included): `string` evaluated at the stand-in
(id = "RV1C", way = "R1's constant given to string: evaluated at the stand-in", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P1C
using TraitWorld
@enforce_fully_typed @trait_module
export r1c
struct Tag1C
    t::Any
    n::Int
end
function r1c(x::T)::Int where {T}
    return length(string(Tag1C(T, 1))) == length(string(Tag1C(Int, 1))) ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR1C; using ..R5_P1C; main(args::Vector{String}) = r1c(length(args)); end
""",
 check = (:holds, "try R5_P1C.r1c(1) == 1 catch; false end"))
