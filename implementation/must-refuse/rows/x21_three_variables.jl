# X21 (the review of FT-S1; choice 2): a method that asks three variables at once. A test by dispatch narrows one
# variable per level; the third level's test is dropped (`depth < 2`, as X7).
(id = "X21", way = "dispatch: a method that asks three variables (three levels)", finding = "FT-S1 review (choice 2)", expect = :refuse,
 package = raw"""
module MR_PX21
using TraitWorld
@enforce_fully_typed @trait_module
export pick3
helper(x, y, z) = 0
helper(x::Int, y::Int, z::Int) = "three ints"
function pick3(x::T, y::U, z::V)::Int where {T, U, V}
    return helper(x, y, z)
end
end
""",
 program = raw"""
module MR_ProgX21; using ..MR_PX21; main(args::Vector{String}) = pick3(length(args), 2, 3); end
""",
 check = (:fully_typed, :MR_ProgX21))
