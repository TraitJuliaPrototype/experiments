# X18 (the review of FT-S1): two methods ambiguous at the instance, neither at the stand-in.
(id = "X18", way = "dispatch: an ambiguity at Int", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX18
using TraitWorld
@enforce_fully_typed @trait_module
export picka
helper(x, y::Int) = 1
helper(x::Int, y) = 2
function picka(x::T)::Int where {T}
    return helper(x, 1)
end
end
""",
 program = raw"""
module MR_ProgX18; using ..MR_PX18; main(args::Vector{String}) = picka(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX18))
