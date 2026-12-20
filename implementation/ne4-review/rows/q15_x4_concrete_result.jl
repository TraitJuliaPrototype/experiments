# Q15 (the review of ne4, 2026-12-20): X4 with a concrete declared result: a callable struct second method
(id = "Q15", way = "X4 with a concrete declared result: a callable struct second method", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P15
using TraitWorld
@enforce_fully_typed @trait_module
export q15
struct Helper15 end
(::Helper15)(x) = 1
(::Helper15)(x::Int) = "an int"
const helper15 = Helper15()
function q15(x::T)::Int where {T}
    return helper15(x)
end
end
""",
 program = raw"""
module Q4_ProgQ15; using ..Q4_P15; main(args::Vector{String}) = q15(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ15))
