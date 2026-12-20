# Q25 (the review of ne4, 2026-12-20): an own generated function at a tuple holding the open value
(id = "Q25", way = "an own generated function at a tuple holding the open value", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P25
using TraitWorld
@enforce_fully_typed @trait_module
export q25
@generated g25(t) = t <: Tuple{Int} ? :("an int") : :(1)
function q25(x::T)::Int where {T}
    return g25((x,))
end
end
""",
 program = raw"""
module Q4_ProgQ25; using ..Q4_P25; main(args::Vector{String}) = q25(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ25))
