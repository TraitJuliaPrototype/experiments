# RS6 (the review of the new engine, 2026-12-20; probe S6 of `../../ne-review/probes.jl`): x::Integer at the stand-in: the rest of the method is dead. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS6", way = "x::Integer at the stand-in: the rest of the method is dead", finding = "the review of the new engine, S6", expect = :refuse,
 package = raw"""
module RV_PS6
using TraitWorld
@enforce_fully_typed @trait_module
export rs6
function rs6(x::T)::Int where {T}
    y = x::Integer
    return y isa Int ? "an int" : 1
end
end
""",
 program = raw"""
module RV_ProgS6; using ..RV_PS6; main(args::Vector{String}) = rs6(length(args)); end
""",
 check = (:fully_typed, :RV_ProgS6))
