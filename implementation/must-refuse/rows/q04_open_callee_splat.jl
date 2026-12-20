# Q4 (the review of ne4, 2026-12-20): an open value called through a splat (Core._apply_iterate)
(id = "Q4", way = "an open value called through a splat (Core._apply_iterate)", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P4
using TraitWorld
@enforce_fully_typed @trait_module
export q4
function q4(f::F, n::Int)::Int where {F}
    t = (n,)
    return f(t...) + 1
end
end
""",
 program = raw"""
module Q4_ProgQ4; using ..Q4_P4; main(args::Vector{String}) = q4(string, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ4))
