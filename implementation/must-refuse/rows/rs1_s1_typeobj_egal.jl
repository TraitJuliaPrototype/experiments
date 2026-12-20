# RS1 (the review of the new engine, 2026-12-20; probe S1 of `../../ne-review/probes.jl`): T === Int at a static parameter: folded at the stand-in. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS1", way = "T === Int at a static parameter: folded at the stand-in", finding = "the review of the new engine, S1", expect = :refuse,
 package = raw"""
module RV_PS1
using TraitWorld
@enforce_fully_typed @trait_module
export rs1
function rs1(x::T)::Int where {T}
    return T === Int ? "an int" : 1
end
end
""",
 program = raw"""
module RV_ProgS1; using ..RV_PS1; main(args::Vector{String}) = rs1(length(args)); end
""",
 check = (:fully_typed, :RV_ProgS1))
