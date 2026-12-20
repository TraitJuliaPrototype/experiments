# Q17 (the review of ne4, 2026-12-20): X14 with a concrete declared result: something(x)
(id = "Q17", way = "X14 with a concrete declared result: something(x)", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P17
using TraitWorld
@enforce_fully_typed @trait_module
export q17
function q17(x::T)::Int where {T}
    return something(x)
end
end
""",
 program = raw"""
module Q4_ProgQ17; using ..Q4_P17; main(args::Vector{String}) = q17(Some(string(length(args)))); end
""",
 check = (:fully_typed, :Q4_ProgQ17))
