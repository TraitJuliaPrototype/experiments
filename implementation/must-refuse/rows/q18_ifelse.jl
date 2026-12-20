# Q18 (the review of ne4, 2026-12-20): Core.ifelse at a test of the open value
(id = "Q18", way = "Core.ifelse at a test of the open value", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P18
using TraitWorld
@enforce_fully_typed @trait_module
export q18
function q18(x::T)::Int where {T}
    return Core.ifelse(x isa Int, "an int", 1)
end
end
""",
 program = raw"""
module Q4_ProgQ18; using ..Q4_P18; main(args::Vector{String}) = q18(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ18))
