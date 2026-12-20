# Q7 (the review of ne4, 2026-12-20): the module own function given to Julia undeclared foreach at an open value
(id = "Q7", way = "the module own function given to Julia undeclared foreach at an open value", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P7
using TraitWorld
@enforce_fully_typed @trait_module
export q7
hc7(y::Integer) = 2
function q7(x::T)::Int where {T}
    foreach(hc7, (x,))
    return 1
end
end
""",
 program = raw"""
module Q4_ProgQ7; using ..Q4_P7; main(args::Vector{String}) = q7(1.5 * length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ7))
