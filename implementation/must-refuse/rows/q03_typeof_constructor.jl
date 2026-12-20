# Q3 (the review of ne4, 2026-12-20): typeof(x)(0), then a wrong result
(id = "Q3", way = "typeof(x)(0), then a wrong result", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P3
using TraitWorld
@enforce_fully_typed @trait_module
export q3
function q3(x::T)::Int where {T}
    typeof(x)(0)
    return "zero"
end
end
""",
 program = raw"""
module Q4_ProgQ3; using ..Q4_P3; main(args::Vector{String}) = q3(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ3))
