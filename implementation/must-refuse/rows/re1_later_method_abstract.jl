# RE1 (the review of the new engine, 2026-12-20; probe E1 of `../../ne-review/probes.jl`, L1's shape with the bounds
# engine switched on, which had no edit path at ne3 a141563): here the owner's later method is taken at an abstract type,
# so that the entry checked again reads it at a fresh stand-in's arm. `pickl(1)` raises.
(id = "RE1", way = "a method added later by the owner at an abstract type (the edit path)", finding = "the review of the new engine, E1", expect = :refuse,
 package = raw"""
module RV_PE1
using TraitWorld
@enforce_fully_typed @trait_module
export pickl
helper(x) = x
function pickl(x::T)::T where {T}
    return helper(x)
end
end
""",
 after = raw"""
@eval RV_PE1 helper(x::Integer) = "an integer"
""",
 program = raw"""
module RV_ProgE1; using ..RV_PE1; main(args::Vector{String}) = pickl(length(args)); end
""",
 check = (:fully_typed, :RV_ProgE1))
