# W3B (the review of ne7, 2026-12-21): W3 by a constructor: `Vector{Int}(strs)` at `strs::Vector{String}`
(id = "W3B", way = "Vector{Int}(::Vector{String}): a MethodError inside Julia's copy", finding = "the review of ne7", expect = :refuse,
 package = raw"""
module R7_P3B
using TraitWorld
@enforce_fully_typed @trait_module
export w3b
function w3b(x::Int)::Int
    strs = [string(x)]
    v = Vector{Int}(strs)
    return length(v)
end
end
""",
 program = raw"""
module R7_ProgW3B; using ..R7_P3B; main(args::Vector{String}) = w3b(length(args)); end
""",
 check = (:holds, "try R7_P3B.w3b(1) == 1 catch; false end"))
