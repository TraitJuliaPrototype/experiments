# Q16 (the review of ne4, 2026-12-20): X6 with a concrete declared result: dispatch at a splatted call
(id = "Q16", way = "X6 with a concrete declared result: dispatch at a splatted call", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P16
using TraitWorld
@enforce_fully_typed @trait_module
export q16
helper16(x) = 1
helper16(x::Int) = "an int"
function q16(x::T)::Int where {T}
    t = (x,)
    return helper16(t...)
end
end
""",
 program = raw"""
module Q4_ProgQ16; using ..Q4_P16; main(args::Vector{String}) = q16(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ16))
