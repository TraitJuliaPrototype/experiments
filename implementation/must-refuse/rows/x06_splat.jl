# X6 (the review of FT-S1): a splatted call lowers to the builtin `Core._apply_iterate`, which the walk skips.
(id = "X6", way = "dispatch at a splatted call", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX6
using TraitWorld
@enforce_fully_typed @trait_module
export picks
helper(x) = x
helper(x::Int) = "an int"
function picks(x::T)::T where {T}
    t = (x,)
    return helper(t...)
end
end
""",
 program = raw"""
module MR_ProgX6; using ..MR_PX6; main(args::Vector{String}) = picks(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX6))
