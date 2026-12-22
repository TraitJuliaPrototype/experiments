# E7P2 (stage ne7, finding 349's pattern): v[1] = y and d[y] = 1 at element types Union{Int, String}: every split returns
(id = "E7P2", way = "v[1] = y and d[y] = 1 at element types Union{Int, String}: every split returns", finding = "stage ne7, finding 349", expect = :pass,
 package = raw"""
module E7_P2
using TraitWorld
@enforce_fully_typed @trait_module
export e7p2
function e7p2(x::Int)::Int
    v = Union{Int, String}[0]
    d = Dict{Union{Int, String}, Int}()
    y = x > 0 ? "one" : x
    v[1] = y
    d[y] = 1
    return length(v) + length(d)
end
end
""",
 program = raw"""
module E7_ProgP2; using ..E7_P2; main(args::Vector{String}) = e7p2(length(args) + 1); end
""",
 check = (:holds, "E7_P2.e7p2(1) == 2 && E7_P2.e7p2(0) == 2"))
