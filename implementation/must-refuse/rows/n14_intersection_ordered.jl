# N14 (the Opus review of FT-T2, H4): no false refusal. `T <: All{Arithmetic, Comparable}`, `a + a` beside `isless(a, b)`:
# read at the intersection's box, the sum is an `Additive`, no `T`.
(id = "N14", way = "no false refusal: a + a at T <: All{Arithmetic, Comparable}", finding = "FT-T2 review, H4", expect = :pass, deviation = "T-200",
 package = raw"""
module MR_PN14
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export mx
function mx(a::T, b::T)::T where {T <: All{Arithmetic, Comparable}}
    return isless(a, b) ? b + b : a + a
end
end
""",
 program = raw"""
module MR_ProgN14; using ..MR_PN14; main(args::Vector{String}) = (mx(1, length(args)); 0); end
""",
 check = (:fully_typed, :MR_ProgN14))
