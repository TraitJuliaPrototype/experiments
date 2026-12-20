# Q11 (the review of ne4, 2026-12-20): open issue 325: a settled own call at an element of Vector{Real}, a field read in the callee
(id = "Q11", way = "open issue 325: a settled own call at an element of Vector{Real}, a field read in the callee", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P11
using TraitWorld
@enforce_fully_typed @trait_module
export q11
gq11(x::Real) = (getfield(x, :num); 2)
q11(v::Vector{Real})::Int = gq11(v[1])
end
""",
 program = raw"""
module Q4_ProgQ11; using ..Q4_P11; main(args::Vector{String}) = q11(Real[1.5 * length(args)]); end
""",
 check = (:fully_typed, :Q4_ProgQ11))
