# Q9 (the review of ne4, 2026-12-20): the module own function given to Julia map over a tuple at an open value
(id = "Q9", way = "the module own function given to Julia map over a tuple at an open value", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P9
using TraitWorld
@enforce_fully_typed @trait_module
export q9
hc9(y::Integer) = 2
function q9(x::T)::Int where {T}
    return map(hc9, (x,))[1]
end
end
""",
 program = raw"""
module Q4_ProgQ9; using ..Q4_P9; main(args::Vector{String}) = q9(1.5 * length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ9))
