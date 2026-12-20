# E5E2 (stage ne5, 2026-12-20): open issue 325: a settled own call at a field of type Union{Nothing, Real}, a field read in the callee
(id = "E5E2", way = "open issue 325: a settled own call at a field of type Union{Nothing, Real}, a field read in the callee", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5E2
using TraitWorld
@enforce_fully_typed @trait_module
export e5e2, W5b
struct W5b
    r::Union{Nothing, Real}
end
g5f(x::Nothing) = 0
g5f(x::Real) = (getfield(x, :num); 2)
e5e2(w::W5b)::Int = g5f(w.r)
end
""",
 program = raw"""
module N5_ProgE5E2; using ..N5_PE5E2; main(args::Vector{String}) = e5e2(W5b(1.5 * length(args))); end
""",
 check = (:fully_typed, :N5_ProgE5E2))
