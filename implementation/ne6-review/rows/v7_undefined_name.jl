# V7 (the review of ne6, 2026-12-20): a misspelt function name in the module's own code (`lenght(v)`): every run raises an
# `UndefVarError`
(id = "V7", way = "a misspelt function name (lenght): every run raises an UndefVarError", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P7
using TraitWorld
@enforce_fully_typed @trait_module
export v7
function v7(x::Int)::Int
    v = [x]
    return lenght(v)
end
end
""",
 program = raw"""
module R6_ProgV7; using ..R6_P7; main(args::Vector{String}) = v7(length(args)); end
""",
 check = (:holds, "try R6_P7.v7(1); true catch; false end"))
