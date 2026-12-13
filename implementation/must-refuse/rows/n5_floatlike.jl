# N5 (FT-T2; traits §10.6): no false refusal. Generic float code at `T <: FloatLike`: `isnan`, `/`, `eps`, `+`, each of
# the variable's type.
(id = "N5", way = "no false refusal: isnan, /, eps and + at T <: FloatLike", finding = "FT-T2", expect = :pass,
 package = raw"""
module MR_PN5
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export safediv
function safediv(a::T, b::T)::T where {T <: FloatLike}
    isnan(b) && return b
    return a / (b + eps(b))
end
end
""",
 program = raw"""
module MR_ProgN5; using ..MR_PN5; main(args::Vector{String}) = Int(round(safediv(1.0, 2.0)) + round(safediv(1.0f0, 2.0f0))); end
""",
 check = (:fully_typed, :MR_ProgN5))
