# V2 (the review of ne6, 2026-12-20): a constant of more than 100,000 objects beside the stand-in's type object, past the
# predicate's budget: `(T, BIG) === (Int, BIG)` must not fold at the stand-in
(id = "V2", way = "a constant past the predicate's budget (100,001 objects) beside the type object, compared by ===", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P2
using TraitWorld
@enforce_fully_typed @trait_module
export v2
const BIG = [Ref(i) for i in 1:100_001]
function v2(x::T)::Int where {T}
    return (T, BIG) === (Int, BIG) ? "an int" : 1
end
end
""",
 program = raw"""
module R6_ProgV2; using ..R6_P2; main(args::Vector{String}) = v2(length(args)); end
""",
 check = (:holds, "try R6_P2.v2(1) == 1 catch; false end"))
