# Q13 (the review of ne4, 2026-12-20): A1 with a concrete declared result: helper second method at Int
(id = "Q13", way = "A1 with a concrete declared result: helper second method at Int", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P13
using TraitWorld
@enforce_fully_typed @trait_module
export q13
helper13(x) = 1
helper13(x::Int) = "an int"
function q13(x::T)::Int where {T}
    return helper13(x)
end
end
""",
 program = raw"""
module Q4_ProgQ13; using ..Q4_P13; main(args::Vector{String}) = q13(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ13))
