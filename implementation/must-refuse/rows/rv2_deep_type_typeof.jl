# R2 (the review of ne5, 2026-12-20): a stand-in at depth 13 of an argument's type (`holds_standin` stops at depth 12
# and reads "no stand-in"): `typeof(x) === …{Int}` folded by Julia at the stand-in
(id = "RV2", way = "a stand-in at depth 13 of an argument's type: typeof(x) === W{Int} folded", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P2
using TraitWorld
@enforce_fully_typed @trait_module
export r2, D13
const D13{X} = Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{X}}}}}}}}}}}}}
function r2(x::D13{T})::Int where {T}
    return typeof(x) === D13{Int} ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR2; using ..R5_P2; main(args::Vector{String}) = r2(D13{Int}()); end
""",
 check = (:holds, "try R5_P2.r2(R5_P2.D13{Int}()) == 1 catch; false end"),
 deviation = "T-205")
