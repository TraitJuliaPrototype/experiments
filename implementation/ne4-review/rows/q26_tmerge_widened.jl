# Q26 (the review of ne4, 2026-12-20): a join of the open value with three concrete types, widened by Julia's tmerge to a type that holds no stand-in; a field read in the settled own callee
(id = "Q26", way = "tmerge widens a union holding the stand-in to Any; a field read in the settled own callee", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P26
using TraitWorld
@enforce_fully_typed @trait_module
export q26
gq26(y) = (getfield(y, :num); 2)
function q26(x::T, k::Int)::Int where {T}
    y = k == 1 ? x : k == 2 ? 1 : k == 3 ? 2.0 : Int32(3)
    return gq26(y)
end
end
""",
 program = raw"""
module Q4_ProgQ26; using ..Q4_P26; main(args::Vector{String}) = q26(1.5, length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ26))
