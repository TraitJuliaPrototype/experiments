# X8c (the review of FT-S1, the control of X8): the same branch in a callee with one method.
(id = "X8c", way = "a branch on ismutable in a callee with one method (X8's control)", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX8c
using TraitWorld
@enforce_fully_typed @trait_module
export nameof8c
only_str(s::String) = s
helper(x) = ismutable(x) ? "m" : only_str(x)
function nameof8c(x::T)::String where {T}
    return helper(x)
end
end
""",
 program = raw"""
module MR_ProgX8c; using ..MR_PX8c; main(args::Vector{String}) = length(nameof8c(length(args))); end
""",
 check = (:fully_typed, :MR_ProgX8c))
