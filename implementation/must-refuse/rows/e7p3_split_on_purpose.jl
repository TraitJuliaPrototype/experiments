# E7P3 (stage ne7, finding 349's pattern): first(t) at t a Union{Tuple{Int}, Tuple{}}: the empty tuple's split raises an ArgumentError on purpose
(id = "E7P3", way = "first(t) at t a Union{Tuple{Int}, Tuple{}}: the empty tuple's split raises an ArgumentError on purpose", finding = "stage ne7, finding 349", expect = :pass,
 package = raw"""
module E7_P3
using TraitWorld
@enforce_fully_typed @trait_module
export e7p3
function e7p3(x::Int)::Int
    t = x > 0 ? (x,) : ()
    return first(t)
end
end
""",
 program = raw"""
module E7_ProgP3; using ..E7_P3; main(args::Vector{String}) = e7p3(length(args) + 1); end
""",
 check = (:holds, "E7_P3.e7p3(1) == 1"))
