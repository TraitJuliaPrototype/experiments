# Q1 (the review of ne4, 2026-12-20): an open value called as a function: f(n) at F unbounded
(id = "Q1", way = "an open value called as a function: f(n) at F unbounded", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P1
using TraitWorld
@enforce_fully_typed @trait_module
export q1
function q1(f::F, n::Int)::Int where {F}
    return f(n) + 1
end
end
""",
 program = raw"""
module Q4_ProgQ1; using ..Q4_P1; main(args::Vector{String}) = q1(string, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ1))
