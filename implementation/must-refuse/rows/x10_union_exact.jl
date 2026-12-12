# X10 (the review of FT-S1; choice 3): a method that binds the variable exactly to a small union, a declared type
# (traits §14.2: "a union of at most four such"). Choice 3 narrows nothing at an exact binding that is not concrete.
(id = "X10", way = "dispatch: an exact binding at Vector{Union{Int, Missing}}", finding = "FT-S1 review (choice 3)", expect = :refuse,
 package = raw"""
module MR_PX10
using TraitWorld
@enforce_fully_typed @trait_module
export pickv
helper(x) = x
helper(x::Vector{Union{Int, Missing}}) = "a column with missings"
function pickv(v::Vector{T})::Vector{T} where {T}
    return helper(v)
end
end
""",
 program = raw"""
module MR_ProgX10; using ..MR_PX10; main(args::Vector{String}) = length(pickv(Union{Int, Missing}[length(args), missing])); end
""",
 check = (:fully_typed, :MR_ProgX10))
