# X13 (the review of FT-S1; choice 4): an `isa` at a union.
(id = "X13", way = "an isa at a union: x isa Union{Int, String}", finding = "FT-S1 review (choice 4)", expect = :refuse,
 package = raw"""
module MR_PX13
using TraitWorld
@enforce_fully_typed @trait_module
export lenu
only_str(s::String) = 1
function lenu(x::T)::Int where {T}
    return x isa Union{Int, String} ? only_str(x) : 0
end
end
""",
 program = raw"""
module MR_ProgX13; using ..MR_PX13; main(args::Vector{String}) = lenu(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX13))
