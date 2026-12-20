# RS9 (the review of the new engine, 2026-12-20; probe S9 of `../../ne-review/probes.jl`): fieldtype(T, 1) at the stand-in's type object: the rest is dead. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS9", way = "fieldtype(T, 1) at the stand-in's type object: the rest is dead", finding = "the review of the new engine, S9", expect = :refuse,
 package = raw"""
module RV_PS9
using TraitWorld
@enforce_fully_typed @trait_module
export rs9
function rs9(x::T)::Int where {T}
    F = fieldtype(T, 1)
    return "after fieldtype"
end
end
""",
 program = raw"""
module RV_ProgS9; using ..RV_PS9; main(args::Vector{String}) = rs9(Complex(length(args), 1)); end
""",
 check = (:fully_typed, :RV_ProgS9))
