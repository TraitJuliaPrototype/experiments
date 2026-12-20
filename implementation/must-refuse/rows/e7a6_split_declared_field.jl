# E7A6 (stage ne7, finding 349's pattern): push! of a field declared Union{Int, String} to a Vector{Int}: a declared union, not a branch
(id = "E7A6", way = "push! of a field declared Union{Int, String} to a Vector{Int}: a declared union, not a branch", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A6
using TraitWorld
@enforce_fully_typed @trait_module
export e7a6, HoldA6
struct HoldA6
    y::Union{Int, String}
end
function e7a6(h::HoldA6)::Int
    v = Int[]
    push!(v, h.y)
    return length(v)
end
end
""",
 program = raw"""
module E7_ProgA6; using ..E7_A6; main(args::Vector{String}) = e7a6(HoldA6(string(length(args)))); end
""",
 check = (:holds, "try E7_A6.e7a6(E7_A6.HoldA6(\"one\")) == 1 catch; false end"),
 deviation = "T-208")
