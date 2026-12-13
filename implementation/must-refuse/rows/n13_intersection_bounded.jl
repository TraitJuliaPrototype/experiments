# N13 (the Opus review of FT-T2, H4): no false refusal. T-199's pattern at an intersection: `T <: All{IntegerLike,
# Bounded}` is read at its box, not at a stand-in under the intersection, so `typemax(a) - a` is refused (rule 13 at
# `-(::Bounded, ::Dynamic{...})`, rule 16 at the result).
(id = "N13", way = "no false refusal: typemax(a) - a at T <: All{IntegerLike, Bounded}", finding = "FT-T2 review, H4", expect = :pass, deviation = "T-200",
 package = raw"""
module MR_PN13
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export room
function room(a::T)::T where {T <: All{IntegerLike, Bounded}}
    return typemax(a) - a
end
end
""",
 program = raw"""
module MR_ProgN13; using ..MR_PN13; main(args::Vector{String}) = Int(room(Int8(length(args)))); end
""",
 check = (:fully_typed, :MR_ProgN13))
