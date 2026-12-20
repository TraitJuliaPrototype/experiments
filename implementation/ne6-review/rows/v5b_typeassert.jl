# V5B (the review of ne6, 2026-12-20): an assertion that fails at every run in the module's own code (`y::Int` at a
# `String`): Julia's `typeassert` at concrete types, `Union{}`, the rest dead
(id = "V5B", way = "an assertion y::Int at a String in the module's own code: every run raises a TypeError", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P5B
using TraitWorld
@enforce_fully_typed @trait_module
export v5b
function v5b(x::Int)::Int
    y = string(x)
    return y::Int
end
end
""",
 program = raw"""
module R6_ProgV5B; using ..R6_P5B; main(args::Vector{String}) = v5b(length(args)); end
""",
 check = (:holds, "try R6_P5B.v5b(1); true catch; false end"))
