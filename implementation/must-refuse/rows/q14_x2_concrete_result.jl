# Q14 (the review of ne4, 2026-12-20): X2 with a concrete declared result: dispatch inside a capturing closure
(id = "Q14", way = "X2 with a concrete declared result: dispatch inside a capturing closure", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P14
using TraitWorld
@enforce_fully_typed @trait_module
export q14
helper14(x) = 1
helper14(x::Int) = "an int"
function q14(x::T)::Int where {T}
    c = () -> helper14(x)
    return c()
end
end
""",
 program = raw"""
module Q4_ProgQ14; using ..Q4_P14; main(args::Vector{String}) = q14(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ14))
