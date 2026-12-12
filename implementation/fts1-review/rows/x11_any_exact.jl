# X11 (the review of FT-S1; choice 3, finding 6(b)): an exact binding at `Vector{Any}`, reached only at `T = Any`, which
# is no declared type. Choice 3 makes it the program's; the program's check names the package.
(id = "X11", way = "dispatch: an exact binding at Vector{Any}", finding = "FT-S1 review (choice 3)", expect = :refuse,
 package = raw"""
module MR_PX11
using TraitWorld
@enforce_fully_typed @trait_module
export pickw
helper(x) = x
helper(x::Vector{Any}) = "untyped"
function pickw(v::Vector{T})::Vector{T} where {T}
    return helper(v)
end
end
""",
 program = raw"""
module MR_ProgX11; using ..MR_PX11; main(args::Vector{String}) = length(pickw(Any[length(args)])); end
""",
 check = (:fully_typed, :MR_ProgX11))
