# R2B (the review of ne5, 2026-12-20): R2 with `isa`: `x isa …{Int}` folded to false at the stand-in
(id = "RV2B", way = "a stand-in at depth 13 of an argument's type: x isa W{Int} folded", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P2B
using TraitWorld
@enforce_fully_typed @trait_module
export r2b, D13B
const D13B{X} = Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{X}}}}}}}}}}}}}
function r2b(x::D13B{T})::Int where {T}
    return x isa D13B{Int} ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR2B; using ..R5_P2B; main(args::Vector{String}) = r2b(D13B{Int}()); end
""",
 check = (:holds, "try R5_P2B.r2b(R5_P2B.D13B{Int}()) == 1 catch; false end"),
 deviation = "T-205")
