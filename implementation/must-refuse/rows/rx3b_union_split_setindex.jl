# RX3B (the review of ne6's V3B, 2026-12-20): V3 with `setindex!` and `convert` written out: `v[1] = y`, `y::Union{Int, String}`
(id = "RX3B", way = "v[1] = y at Vector{Int}, y a Union{Int, String}: one split raises a MethodError in Julia's code", finding = "the review of ne6, finding 349", expect = :refuse,
 package = raw"""
module R6_P3B
using TraitWorld
@enforce_fully_typed @trait_module
export v3b
function v3b(x::Int)::Int
    v = [0]
    y = x > 0 ? "one" : x
    v[1] = y
    return v[1]
end
end
""",
 program = raw"""
module R6_ProgV3B; using ..R6_P3B; main(args::Vector{String}) = v3b(length(args) + 1); end
""",
 check = (:holds, "try R6_P3B.v3b(1) == 0 catch; false end"),
 deviation = "T-208")
