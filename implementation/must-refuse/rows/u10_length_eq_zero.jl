# U10 (the review of FT-T1; traits §10.1, §10.6's numeric hierarchy, the rule "a branch needs a Bool"): `HasLength`'s
# length type is known by `IntegerLike` alone, whose contract has `<=` and `isless` but not `==`. A `pass` row: the most
# common test of a length, `length(xs) == 0` in a branch, at a variable bounded by `HasLength`.
(id = "U10", way = "no false refusal: length(xs) == 0 in a branch, xs bounded by HasLength", finding = "FT-T1 review", expect = :pass, deviation = "T-199, and IntegerLike without == (D7, the numeric tier)",
 package = raw"""
module MR_PU10
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export noneof
function noneof(xs::X)::Bool where {X <: HasLength}
    if length(xs) == zero(length(xs))
        return true
    end
    return false
end
end
""",
 program = raw"""
module MR_ProgU10; using ..MR_PU10; main(args::Vector{String}) = noneof(args) ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgU10))
