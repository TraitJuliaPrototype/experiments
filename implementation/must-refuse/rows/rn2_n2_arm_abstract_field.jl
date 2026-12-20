# RN2 (the review of the new engine, 2026-12-20; probe N2 of `../../ne-review/probes.jl`): the own function's arm at an abstract type: a field read at Real. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RN2", way = "the own function's arm at an abstract type: a field read at Real", finding = "the review of the new engine, N2", expect = :refuse,
 package = raw"""
module RV_PN2
using TraitWorld
@enforce_fully_typed @trait_module
export rn2
gq(x) = 1
gq(x::Real) = (getfield(x, :num); 2)
function rn2(x::T)::Int where {T}
    return gq(x)
end
end
""",
 program = raw"""
module RV_ProgN2; using ..RV_PN2; main(args::Vector{String}) = rn2(1.5 * length(args)); end
""",
 check = (:fully_typed, :RV_ProgN2))
