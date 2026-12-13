# T7 (FT-T1; traits §10.6): no false refusal. A conversion at a variable bounded by `ConvertsTo{Float64}` is the set's
# operation: the package check reads it at the variable's box by its declared result. (`ConvertsTo{T}` has no kept
# forms, T-198: a box made at run time has no conversion, which gate n103 pins; the check does not see it.)
(id = "T7", way = "no false refusal: ConvertsTo{Float64}'s operation at a bounded variable", finding = "FT-T1", expect = :pass,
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
