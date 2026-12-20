# Q12 (the review of ne4, 2026-12-20): open issue 325: a settled own call at Real, a test of typeof in the callee folds wrong
(id = "Q12", way = "open issue 325: a settled own call at Real, a test of typeof in the callee folds wrong", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P12
using TraitWorld
@enforce_fully_typed @trait_module
export q12
gq12(x::Real) = sizeof(x) == 8 ? 1 : "small"
q12(v::Vector{Real})::Int = gq12(v[1])
end
""",
 program = raw"""
module Q4_ProgQ12; using ..Q4_P12; main(args::Vector{String}) = q12(Real[Int32(length(args))]); end
""",
 check = (:fully_typed, :Q4_ProgQ12))
