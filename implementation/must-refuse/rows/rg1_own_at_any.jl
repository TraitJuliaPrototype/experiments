# RG1 (the review of the new engine, 2026-12-20; probe G1 of `../../ne-review/probes.jl`, here with a signature rule 6
# admits): the module's own function at `Any` (an element of a `Vector{Any}` the method builds), left to dispatch among
# the function's methods at run time. Accepted by the bounds engine at ne3 a141563 (no rule for a call left to dispatch at
# the module's own function); the program raises (`g9(::String)`).
(id = "RG1", way = "the module's own function at Any, left to dispatch (no rule at ne3)", finding = "the review of the new engine, G1", expect = :refuse,
 package = raw"""
module RV_PG1
using TraitWorld
@enforce_fully_typed @trait_module
export rg1
g9(x::Int) = 1
function rg1(x::Int)::Int
    v = Any[string(x)]
    return g9(v[1])
end
end
""",
 program = raw"""
module RV_ProgG1; using ..RV_PG1; main(args::Vector{String}) = rg1(length(args)); end
""",
 check = (:fully_typed, :RV_ProgG1))
