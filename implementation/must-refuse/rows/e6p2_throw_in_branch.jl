# E6P2 (stage ne6, the raise rule's must-pass side): an exception's constructor thrown in a branch, at an open value too
(id = "E6P2", way = "throw(ArgumentError(...)) in a branch, at concrete types and at an open value", finding = "stage ne6, open issue 340", expect = :pass,
 package = raw"""
module E6_P2
using TraitWorld
@enforce_fully_typed @trait_module
export e6p2, e6p2b
function e6p2(x::Int)::Int
    x < 0 && throw(ArgumentError("negative"))
    return x + 1
end
function e6p2b(x::Vector{T})::Int where {T}
    isempty(x) && throw(ArgumentError("empty"))
    return length(x)
end
end
""",
 program = raw"""
module E6_ProgP2; using ..E6_P2; main(args::Vector{String}) = e6p2(length(args)) + e6p2b(args); end
""",
 check = (:fully_typed, :E6_ProgP2))
