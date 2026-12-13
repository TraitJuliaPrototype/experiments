# T1 (FT-T1; traits §10.5, §13; T-193): X14 in a module restricted to the surface. `something` is Base's undeclared
# function, outside `TraitBase`: the module sees only declared signatures and the traits' operations, so rule 14's
# residual cannot arise in its own code. Refused by the surface check, at its line.
(id = "T1", way = "X14 restricted to the surface: something(x) is outside TraitBase", finding = "FT-T1 (T-193 for code in the surface)", expect = :refuse,
 reason = "not in the fully typed surface",
 package = raw"""
module MR_PT1
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export unsome
function unsome(x::T)::T where {T}
    return something(x)
end
end
""",
 program = raw"""
module MR_ProgT1; using ..MR_PT1; main(args::Vector{String}) = unsome(Some(length(args))) isa Some ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgT1))
