# E5E1 (stage ne5, 2026-12-20): open issue 325: a settled own call at a field of type Any, a field read in the callee
(id = "E5E1", way = "open issue 325: a settled own call at a field of type Any, a field read in the callee", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5E1
using TraitWorld
@enforce_fully_typed @trait_module
export e5e1, W5
struct W5
    r
end
g5e(x) = (getfield(x, :num); 2)
e5e1(w::W5)::Int = g5e(w.r)
end
""",
 program = raw"""
module N5_ProgE5E1; using ..N5_PE5E1; main(args::Vector{String}) = e5e1(W5(1.5 * length(args))); end
""",
 check = (:fully_typed, :N5_ProgE5E1))
