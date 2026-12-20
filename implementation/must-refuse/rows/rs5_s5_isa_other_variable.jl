# RS5 (the review of the new engine, 2026-12-20; probe S5 of `../../ne-review/probes.jl`): x isa B at x::A: two variables' stand-ins do not meet. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
# The present check accepts it: traits T-203 (its expected failure there; the bounds engine refuses it).
(id = "RS5", way = "x isa B at x::A: two variables' stand-ins do not meet", finding = "the review of the new engine, S5", expect = :refuse,
 package = raw"""
module RV_PS5
using TraitWorld
@enforce_fully_typed @trait_module
export rs5
function rs5(x::A, y::B)::Int where {A, B}
    if x isa B
        return "same type"
    end
    return 1
end
end
""",
 program = raw"""
module RV_ProgS5; using ..RV_PS5; main(args::Vector{String}) = rs5(length(args), 2); end
""",
 check = (:fully_typed, :RV_ProgS5),
 deviation = "T-203")
