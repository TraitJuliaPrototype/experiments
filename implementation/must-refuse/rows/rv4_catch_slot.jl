# R4 (the review of ne5, 2026-12-20): the stand-in thrown and caught; the `catch` slot's type tested (the exception's
# value read: a uniform head; its test at the generalization)
(id = "RV4", way = "the value thrown at the stand-in, its catch slot tested by isa", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P4
using TraitWorld
@enforce_fully_typed @trait_module
export r4
function r4(x::T)::Int where {T}
    try
        throw(x)
    catch e
        return e isa Int ? "an int" : 1
    end
end
end
""",
 program = raw"""
module R5_ProgR4; using ..R5_P4; main(args::Vector{String}) = r4(length(args)); end
""",
 check = (:holds, "try R5_P4.r4(1) == 1 catch; false end"))
