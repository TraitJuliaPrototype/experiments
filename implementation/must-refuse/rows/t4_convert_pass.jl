# T4 (FT-T1; traits §10.6): no false refusal. `convert`'s identity at an unbounded variable, and a conversion at a
# variable bounded by `ConvertsTo{Float64}` (its operation, at the box), are within `convert`'s declarations; the module
# sees only the surface.
(id = "T4", way = "no false refusal: convert's identity, and ConvertsTo{Float64}'s operation", finding = "FT-T1", expect = :pass,
 package = raw"""
module MR_PT4
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export same, tofloat
function same(x::T)::T where {T}
    return convert(T, x)
end
function tofloat(x::X)::Float64 where {X <: ConvertsTo{Float64}}
    return convert(Float64, x)
end
end
""",
 program = raw"""
module MR_ProgT4; using ..MR_PT4; main(args::Vector{String}) = same(length(args)) + Int(tofloat(Int32(length(args)))); end
""",
 check = (:fully_typed, :MR_ProgT4))
