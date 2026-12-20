# Q5 (the review of ne4, 2026-12-20): an open value called with a keyword (Core.kwcall)
(id = "Q5", way = "an open value called with a keyword (Core.kwcall)", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P5
using TraitWorld
@enforce_fully_typed @trait_module
export q5
function q5(f::F, n::Int)::Int where {F}
    return f(n; base = 10) + 1
end
end
""",
 program = raw"""
module Q4_ProgQ5; using ..Q4_P5; main(args::Vector{String}) = q5(string, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ5))
