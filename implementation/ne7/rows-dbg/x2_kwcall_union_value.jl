# X2 (stage ne7, finding 354): a keyword's value a union, whose every split returns: `reduce(+, (x, 1); init = y)` at
# `y::Union{Int, Float64}`. Julia types the keyword call at `NamedTuple{(:init,), <:Tuple{Union{Int, Float64}}}` as `Any`.
(id = "X2", way = "reduce(+, (x, 1); init = y) at y a Union{Int, Float64}: every split returns", finding = "stage ne7, finding 354", expect = :pass,
 package = raw"""
module E7_X2
using TraitWorld
@enforce_fully_typed @trait_module
export e7x2
function e7x2(x::Int)::Int
    y = x > 1 ? 1.5 : x
    s = reduce(+, (x, 1); init = y)
    return s > 0 ? 1 : 0
end
end
""",
 program = raw"""
module E7_ProgX2; using ..E7_X2; main(args::Vector{String}) = e7x2(length(args) + 1); end
""",
 check = (:holds, "E7_X2.e7x2(1) == 1 && E7_X2.e7x2(2) == 1"))
