# Q8 (the review of ne4, 2026-12-20): a closure capturing the open value given to Julia undeclared foreach
(id = "Q8", way = "a closure capturing the open value given to Julia undeclared foreach", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P8
using TraitWorld
@enforce_fully_typed @trait_module
export q8
hc8(y::Integer) = 2
function q8(x::T)::Int where {T}
    foreach(_ -> hc8(x), 1:2)
    return 1
end
end
""",
 program = raw"""
module Q4_ProgQ8; using ..Q4_P8; main(args::Vector{String}) = q8(1.5 * length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ8))
