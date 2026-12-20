# RS8 (the review of the new engine, 2026-12-20; probe S8 of `../../ne-review/probes.jl`): `Core.sizeof(T)` at the
# stand-in's type object, the layout. Refused by the bounds engine at ne3 a141563 (a field builtin); in the corpus with
# the review's other rows.
(id = "RS8", way = "Core.sizeof(T) at the stand-in's type object: the layout", finding = "the review of the new engine, S8", expect = :refuse,
 package = raw"""
module RV_PS8
using TraitWorld
@enforce_fully_typed @trait_module
export rs8
function rs8(x::T)::Int where {T}
    return Core.sizeof(T) === 0 ? 1 : "not size 0"
end
end
""",
 program = raw"""
module RV_ProgS8; using ..RV_PS8; main(args::Vector{String}) = rs8(length(args)); end
""",
 check = (:fully_typed, :RV_ProgS8))
