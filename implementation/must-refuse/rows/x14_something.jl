# X14 (the review of FT-S1; choice 1): Base's undeclared function with a more specific method Base already has
# (`something(x::Some)` beside `something(x)`): rule 14's residual, listed, not narrowed.
(id = "X14", way = "dispatch in Base's undeclared function: something(x)", finding = "FT-S1 review (choice 1)", expect = :refuse, deviation = "T-193",
 package = raw"""
module MR_PX14
using TraitWorld
@enforce_fully_typed @trait_module
export unsome
function unsome(x::T)::T where {T}
    return something(x)
end
end
""",
 program = raw"""
module MR_ProgX14; using ..MR_PX14; main(args::Vector{String}) = unsome(Some(length(args))) isa Some ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgX14))
