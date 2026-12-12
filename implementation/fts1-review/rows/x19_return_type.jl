# X19 (the review of FT-S1): a branch on inference's result (`Base.promote_op`), a test by methods in disguise.
(id = "X19", way = "a branch on Base.promote_op", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX19
using TraitWorld
@enforce_fully_typed @trait_module
export pickr
only_str(s::String) = 1
function pickr(x::T)::Int where {T}
    return Base.promote_op(only_str, T) === Union{} ? 0 : only_str(x) + 0
end
end
""",
 program = raw"""
module MR_ProgX19; using ..MR_PX19; main(args::Vector{String}) = pickr(string(length(args))) + pickr(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX19))
