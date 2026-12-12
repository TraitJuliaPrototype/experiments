# X8 (the review of FT-S1): a branch that is no type test, in a callee with a second method. The reading where nothing
# is known of the variable (`_generalize`) matches two methods, so `_unopt` gives none, and `_branch_test!` makes no
# claim without it.
(id = "X8", way = "a branch on ismutable in a callee that has a second method", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX8
using TraitWorld
@enforce_fully_typed @trait_module
export nameof8
only_str(s::String) = s
helper(x) = ismutable(x) ? "m" : only_str(x)
helper(x::Float64) = "f"
function nameof8(x::T)::String where {T}
    return helper(x)
end
end
""",
 program = raw"""
module MR_ProgX8; using ..MR_PX8; main(args::Vector{String}) = length(nameof8(length(args))); end
""",
 check = (:fully_typed, :MR_ProgX8))
