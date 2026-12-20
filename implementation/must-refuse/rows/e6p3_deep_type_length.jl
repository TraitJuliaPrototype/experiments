# E6P3 (stage ne6, F1's must-pass side): an argument whose type holds the stand-in at depth 13, read in full, its length
(id = "E6P3", way = "a stand-in at depth 13 of an argument's type, its length (read in full)", finding = "stage ne6, open issue 339", expect = :pass,
 package = raw"""
module E6_P3
using TraitWorld
@enforce_fully_typed @trait_module
export e6p3, D13P
const D13P{X} = Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{Vector{X}}}}}}}}}}}}}
function e6p3(x::D13P{T})::Int where {T}
    return length(x)
end
end
""",
 program = raw"""
module E6_ProgP3; using ..E6_P3; main(args::Vector{String}) = e6p3(D13P{String}()); end
""",
 check = (:fully_typed, :E6_ProgP3))
