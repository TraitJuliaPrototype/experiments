# V1 (the review of ne6, 2026-12-20): a stand-in at depth 300 of an argument's type, past the predicate's limit (256):
# `x isa D300{Int}` must not fold at the stand-in
(id = "V1", way = "a stand-in at depth 300 of an argument's type (past the predicate's limit): x isa W{Int}", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P1
using TraitWorld
@enforce_fully_typed @trait_module
export v1, D300
const D300{X} = Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{X}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}
function v1(x::D300{T})::Int where {T}
    return x isa D300{Int} ? "an int" : 1
end
end
""",
 program = raw"""
module R6_ProgV1; using ..R6_P1; main(args::Vector{String}) = v1(D300{Int}()); end
""",
 check = (:holds, "try R6_P1.v1(R6_P1.D300{Int}()) == 1 catch; false end"))
