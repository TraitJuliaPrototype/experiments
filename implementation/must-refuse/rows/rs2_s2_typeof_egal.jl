# RS2 (the review of the new engine, 2026-12-20; probe S2 of `../../ne-review/probes.jl`): typeof(x) === Int: folded at the stand-in. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS2", way = "typeof(x) === Int: folded at the stand-in", finding = "the review of the new engine, S2", expect = :refuse,
 package = raw"""
module RV_PS2
using TraitWorld
@enforce_fully_typed @trait_module
export rs2
function rs2(x::T)::Int where {T}
    return typeof(x) === Int ? "an int" : 1
end
end
""",
 program = raw"""
module RV_ProgS2; using ..RV_PS2; main(args::Vector{String}) = rs2(length(args)); end
""",
 check = (:fully_typed, :RV_ProgS2))
