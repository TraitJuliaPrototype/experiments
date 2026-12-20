# Q23 (the review of ne4, 2026-12-20): the library unwrap at an open value: no method at the stand-in, the rest dead
(id = "Q23", way = "the library unwrap at an open value: no method at the stand-in, the rest dead", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P23
using TraitWorld
@enforce_fully_typed @trait_module
export q23
function q23(x::T)::Int where {T}
    unwrap(x)
    return "unwrapped"
end
end
""",
 program = raw"""
module Q4_ProgQ23; using ..Q4_P23; main(args::Vector{String}) = q23(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ23))
