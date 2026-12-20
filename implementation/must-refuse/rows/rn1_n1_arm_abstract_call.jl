# RN1 (the review of the new engine, 2026-12-20; probe N1 of `../../ne-review/probes.jl`): the own function's arm at an abstract type: read at Real, no stand-in. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RN1", way = "the own function's arm at an abstract type: read at Real, no stand-in", finding = "the review of the new engine, N1", expect = :refuse,
 package = raw"""
module RV_PN1
using TraitWorld
@enforce_fully_typed @trait_module
export rn1
gn(x) = 1
gn(x::Real) = hn(x)
hn(x::Integer) = 2
function rn1(x::T)::Int where {T}
    return gn(x)
end
end
""",
 program = raw"""
module RV_ProgN1; using ..RV_PN1; main(args::Vector{String}) = rn1(1.5 * length(args)); end
""",
 check = (:fully_typed, :RV_ProgN1))
