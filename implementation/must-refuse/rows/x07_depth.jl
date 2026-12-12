# X7 (the review of FT-S1): a third level of narrowing. `_walk_and_narrow!` narrows while `depth < 2`; the tests a
# reading at depth 2 meets are dropped, with no fault and no line in the report.
(id = "X7", way = "a test met at the third level of narrowing", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX7
using TraitWorld
@enforce_fully_typed @trait_module
export pickd
helper(x) = x
helper(x::Int) = "an int"
function pickd(x::T)::T where {T}
    if x isa Integer
        if x isa Signed
            return helper(x)
        end
    end
    return x
end
end
""",
 program = raw"""
module MR_ProgX7; using ..MR_PX7; main(args::Vector{String}) = pickd(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX7))
