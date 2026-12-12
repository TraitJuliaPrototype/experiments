# T7 (FT-T1; traits §10.6; T-198): no false refusal. A conversion at a variable bounded by `ConvertsTo{Float64}` is the
# set's operation: the package check reads it at the variable's box. `ConvertsTo{T}` has no kept forms (T-198): no
# method of `convert` takes its box, so the check refuses it, an expected failure.
(id = "T7", way = "no false refusal: ConvertsTo{Float64}'s operation at a bounded variable", finding = "FT-T1", expect = :pass,
 deviation = "T-198",
 package = raw"""
module MR_PT7
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export tofloat
function tofloat(x::X)::Float64 where {X <: ConvertsTo{Float64}}
    return convert(Float64, x)
end
end
""",
 program = raw"""
module MR_ProgT7; using ..MR_PT7; main(args::Vector{String}) = Int(tofloat(Int32(length(args)))); end
""",
 check = (:fully_typed, :MR_ProgT7))
