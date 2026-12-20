# Q6 (the review of ne4, 2026-12-20): an open value under Function called: f(n) at F <: Function
(id = "Q6", way = "an open value under Function called: f(n) at F <: Function", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P6
using TraitWorld
@enforce_fully_typed @trait_module
export q6
function q6(f::F, n::Int)::Int where {F <: Function}
    return f(n) + 1
end
end
""",
 program = raw"""
module Q4_ProgQ6; using ..Q4_P6; main(args::Vector{String}) = q6(string, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ6))
