# U12 (the review of FT-T1): U10's control, traits §10.1's own example: `length(xs) + one(length(xs))` at a variable
# bounded by `HasLength`, its result written as an `IntegerLike`, no branch.
(id = "U12", way = "no false refusal: length(xs) + one(length(xs)), xs bounded by HasLength (traits §10.1)", finding = "FT-T1 review", expect = :pass, deviation = "T-199",
 package = raw"""
module MR_PU12
using TraitWorld
@enforce_fully_typed @trait_module
export onemore
function onemore(xs::X)::IntegerLike where {X <: HasLength}
    return length(xs) + one(length(xs))
end
end
""",
 program = raw"""
module MR_ProgU12; using ..MR_PU12; main(args::Vector{String}) = onemore(args) > 0 ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgU12))
