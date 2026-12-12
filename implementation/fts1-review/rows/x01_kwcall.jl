# X1 (the review of FT-S1, 2026-12-12): dispatch through a keyword call. `helper(x; k = 2)` lowers to `Core.kwcall(nt,
# helper, x)`, a function of Core: the dispatch test is asked only at the package's own functions.
(id = "X1", way = "dispatch: a keyword call's second method, at Int", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX1
using TraitWorld
@enforce_fully_typed @trait_module
export pickk
helper(x; k::Int = 1) = x
helper(x::Int; k::Int = 1) = "an int"
function pickk(x::T)::T where {T}
    return helper(x; k = 2)
end
end
""",
 program = raw"""
module MR_ProgX1; using ..MR_PX1; main(args::Vector{String}) = pickk(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX1))
