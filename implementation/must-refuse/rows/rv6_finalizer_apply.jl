# R6 (the review of ne5, 2026-12-20): `_apply_iterate` over a tuple whose element is the stand-in's type object, into
# an own callee that tests it (Julia's own transfer function of `_apply_iterate`, open issue 332)
(id = "RV6", way = "a splat of a tuple holding the stand-in's type object into an own callee that tests it", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P6
using TraitWorld
@enforce_fully_typed @trait_module
export r6
g6(a, b) = a === Int ? "an int" : 1
function r6(x::T)::Int where {T}
    t = (T, x)
    return g6(t...)
end
end
""",
 program = raw"""
module R5_ProgR6; using ..R5_P6; main(args::Vector{String}) = r6(length(args)); end
""",
 check = (:holds, "try R5_P6.r6(1) == 1 catch; false end"),
 deviation = "T-206")
