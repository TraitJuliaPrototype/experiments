# E7P1 (stage ne7, finding 349's pattern): push! of a Union{Int, String} to a Vector{Any}: every split returns
(id = "E7P1", way = "push! of a Union{Int, String} to a Vector{Any}: every split returns", finding = "stage ne7, finding 349", expect = :pass,
 package = raw"""
module E7_P1
using TraitWorld
@enforce_fully_typed @trait_module
export e7p1
function e7p1(x::Int)::Int
    v = Any[]
    y = x > 0 ? "one" : x
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module E7_ProgP1; using ..E7_P1; main(args::Vector{String}) = e7p1(length(args) + 1); end
""",
 check = (:holds, "E7_P1.e7p1(1) == 1 && E7_P1.e7p1(0) == 1"))
