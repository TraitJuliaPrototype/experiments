# Q19 (the review of ne4, 2026-12-20): getfield with a non-constant index at a struct holding the open value
(id = "Q19", way = "getfield with a non-constant index at a struct holding the open value", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P19
using TraitWorld
@enforce_fully_typed @trait_module
export q19, P19
struct P19{A}
    a::A
    b::Int
end
function q19(p::P19{T}, i::Int)::Int where {T}
    return getfield(p, i)
end
end
""",
 program = raw"""
module Q4_ProgQ19; using ..Q4_P19; main(args::Vector{String}) = q19(P19("s", 1), length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ19))
