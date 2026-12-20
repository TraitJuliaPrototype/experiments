# Q2 (the review of ne4, 2026-12-20): a type variable called as a constructor: T(0), then a wrong result
(id = "Q2", way = "a type variable called as a constructor: T(0), then a wrong result", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P2
using TraitWorld
@enforce_fully_typed @trait_module
export q2
function q2(x::T)::Int where {T}
    T(0)
    return "zero"
end
end
""",
 program = raw"""
module Q4_ProgQ2; using ..Q4_P2; main(args::Vector{String}) = q2(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ2))
