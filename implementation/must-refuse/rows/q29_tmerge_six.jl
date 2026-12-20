# Q29 (the review of ne4, 2026-12-20): Q26 with six members in the join (Julia's tmerge widens a long union)
(id = "Q29", way = "tmerge of the stand-in with five concrete types; a field read in the settled own callee", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P29
using TraitWorld
@enforce_fully_typed @trait_module
export q29
gq29(y) = (getfield(y, :num); 2)
function q29(x::T, k::Int)::Int where {T}
    y = k == 1 ? x : k == 2 ? 1 : k == 3 ? 2.0 : k == 4 ? Int32(3) : k == 5 ? 0x04 : Int16(5)
    return gq29(y)
end
end
""",
 program = raw"""
module Q4_ProgQ29; using ..Q4_P29; main(args::Vector{String}) = q29(1.5, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ29))
