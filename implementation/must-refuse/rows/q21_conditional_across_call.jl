# Q21 (the review of ne4, 2026-12-20): a Conditional across an own call at the open value
(id = "Q21", way = "a Conditional across an own call at the open value", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P21
using TraitWorld
@enforce_fully_typed @trait_module
export q21
isint21(y) = y isa Int
function q21(x::T)::Int where {T}
    return isint21(x) ? "an int" : 1
end
end
""",
 program = raw"""
module Q4_ProgQ21; using ..Q4_P21; main(args::Vector{String}) = q21(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ21))
