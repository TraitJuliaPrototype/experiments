# U11 (the review of FT-T1): U10's control, `<=` in place of `==`: `IntegerLike`'s contract has `<=`.
(id = "U11", way = "no false refusal: length(xs) <= 0 in a branch, xs bounded by HasLength", finding = "FT-T1 review", expect = :pass, deviation = "T-199",
 package = raw"""
module MR_PU11
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export noneof11
function noneof11(xs::X)::Bool where {X <: HasLength}
    if length(xs) <= zero(length(xs))
        return true
    end
    return false
end
end
""",
 program = raw"""
module MR_ProgU11; using ..MR_PU11; main(args::Vector{String}) = noneof11(args) ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgU11))
