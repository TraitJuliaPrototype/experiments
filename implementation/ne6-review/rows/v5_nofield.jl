# V5 (the review of ne6, 2026-12-20): a field name that does not exist (`c.m` at a struct with `n` only): every run raises
# a `FieldError`, which Julia's exception type names; the raise rule reads it as a raise on purpose
(id = "V5", way = "c.m at a struct with no field m: every run raises a FieldError", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P5
using TraitWorld
@enforce_fully_typed @trait_module
export v5
struct Cell5
    n::Int
end
function v5(x::Int)::Int
    c = Cell5(x)
    return c.m
end
end
""",
 program = raw"""
module R6_ProgV5; using ..R6_P5; main(args::Vector{String}) = v5(length(args)); end
""",
 check = (:holds, "try R6_P5.v5(1); true catch; false end"))
