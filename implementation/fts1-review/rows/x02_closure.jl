# X2 (the review of FT-S1): a closure that captures the variable. `c()` calls a value that is no constant and no
# singleton: the walk takes only calls whose callee is a constant, so the closure's body is not walked.
(id = "X2", way = "dispatch inside a closure that captures the open value", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX2
using TraitWorld
@enforce_fully_typed @trait_module
export pickc
helper(x) = x
helper(x::Int) = "an int"
function pickc(x::T)::T where {T}
    c = () -> helper(x)
    return c()
end
end
""",
 program = raw"""
module MR_ProgX2; using ..MR_PX2; main(args::Vector{String}) = pickc(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX2))
