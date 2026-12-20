# E7P4 (stage ne7, finding 349's pattern): a keyword call at a union of tuples, and a three-type union, whose every split returns
(id = "E7P4", way = "reduce(+, t; init = 0) at t a Union{Tuple{Int, Int}, Tuple{Bool, Bool}}, push! of a three-type union to a Vector{Any}: every split returns", finding = "stage ne7, finding 349", expect = :pass,
 package = raw"""
module E7_P4
using TraitWorld
@enforce_fully_typed @trait_module
export e7p4
function e7p4(x::Int)::Int
    t = x > 0 ? (true, false) : (x, x)
    s = reduce(+, t; init = 0)
    v = Any[]
    y = x > 1 ? "two" : x > 0 ? :one : x
    push!(v, y)
    return s + length(v)
end
end
""",
 program = raw"""
module E7_ProgP4; using ..E7_P4; main(args::Vector{String}) = e7p4(length(args) + 1); end
""",
 check = (:holds, "E7_P4.e7p4(1) == 2 && E7_P4.e7p4(0) == 1 && E7_P4.e7p4(2) == 2"))
