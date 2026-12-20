# RX3 (the review of ne6's V3, 2026-12-20): at concrete types, another owner's call at a union whose one split raises a
# MethodError inside Julia's code (`push!(::Vector{Int}, ::Union{Int, String})`): Julia's result is not `Union{}`, so the
# raise rule does not read it; settled (one method covers each split)
(id = "RX3", way = "push! of a Union{Int, String} to a Vector{Int}: one split raises a MethodError in Julia's code", finding = "the review of ne6, finding 349", expect = :refuse,
 package = raw"""
module R6_P3
using TraitWorld
@enforce_fully_typed @trait_module
export v3
function v3(x::Int)::Int
    v = Int[]
    y = x > 0 ? "one" : x
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module R6_ProgV3; using ..R6_P3; main(args::Vector{String}) = v3(length(args) + 1); end
""",
 check = (:holds, "try R6_P3.v3(1) == 1 catch; false end"),
 deviation = "T-208")
