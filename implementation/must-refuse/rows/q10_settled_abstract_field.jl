# Q10 (the review of ne4, 2026-12-20): open issue 325: a settled own call at an abstract field type, a field read in the callee
(id = "Q10", way = "open issue 325: a settled own call at an abstract field type, a field read in the callee", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P10
using TraitWorld
@enforce_fully_typed @trait_module
export q10, W10
struct W10
    r::Real
end
gq10(x::Real) = (getfield(x, :num); 2)
q10(w::W10)::Int = gq10(w.r)
end
""",
 program = raw"""
module Q4_ProgQ10; using ..Q4_P10; main(args::Vector{String}) = q10(W10(1.5 * length(args))); end
""",
 check = (:fully_typed, :Q4_ProgQ10))
