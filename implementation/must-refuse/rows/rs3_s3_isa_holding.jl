# RS3 (the review of the new engine, 2026-12-20; probe S3 of `../../ne-review/probes.jl`): v isa Vector{Int} at v::Vector{T}: the branch's type met at the stand-in. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RS3", way = "v isa Vector{Int} at v::Vector{T}: the branch's type met at the stand-in", finding = "the review of the new engine, S3", expect = :refuse,
 package = raw"""
module RV_PS3
using TraitWorld
@enforce_fully_typed @trait_module
export rs3
function rs3(v::Vector{T})::Int where {T}
    if v isa Vector{Int}
        return "a vector of Int"
    end
    return 1
end
end
""",
 program = raw"""
module RV_ProgS3; using ..RV_PS3; main(args::Vector{String}) = rs3([length(args)]); end
""",
 check = (:fully_typed, :RV_ProgS3))
