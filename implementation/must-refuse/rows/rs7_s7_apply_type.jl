# RS7 (the review of the new engine, 2026-12-20; probe S7 of `../../ne-review/probes.jl`): W7{T} at a bounded parameter: the rest of the method is dead. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS7", way = "W7{T} at a bounded parameter: the rest of the method is dead", finding = "the review of the new engine, S7", expect = :refuse,
 package = raw"""
module RV_PS7
using TraitWorld
@enforce_fully_typed @trait_module
export rs7
struct W7{X <: Real}
    x::X
end
function rs7(x::T)::Int where {T}
    W = W7{T}
    return "after W7"
end
end
""",
 program = raw"""
module RV_ProgS7; using ..RV_PS7; main(args::Vector{String}) = rs7(length(args)); end
""",
 check = (:fully_typed, :RV_ProgS7))
