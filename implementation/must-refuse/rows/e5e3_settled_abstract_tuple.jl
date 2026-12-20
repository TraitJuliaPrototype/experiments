# E5E3 (stage ne5, 2026-12-20): open issue 325: a settled own call at a tuple of an abstract type, a field read in the callee
(id = "E5E3", way = "open issue 325: a settled own call at a tuple of an abstract type, a field read in the callee", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5E3
using TraitWorld
@enforce_fully_typed @trait_module
export e5e3, W5c
struct W5c
    t::Tuple{Real, Int}
end
g5g(t::Tuple{Real, Int}) = (getfield(t[1], :num); 2)
e5e3(w::W5c)::Int = g5g(w.t)
end
""",
 program = raw"""
module N5_ProgE5E3; using ..N5_PE5E3; main(args::Vector{String}) = e5e3(W5c((1.5 * length(args), 1))); end
""",
 check = (:fully_typed, :N5_ProgE5E3))
