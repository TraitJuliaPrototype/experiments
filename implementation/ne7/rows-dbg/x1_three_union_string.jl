# X1 (stage ne7, finding 354): a call over a three-type union whose methods in all are more than Julia's limit for the
# call, which Julia splits (one method per split): `string(y)` at `y::Union{Int, Float64, Bool}`. Every split returns.
(id = "X1", way = "length(string(y)) at y a Union{Int, Float64, Bool}: every split returns", finding = "stage ne7, finding 354", expect = :pass,
 package = raw"""
module E7_X1
using TraitWorld
@enforce_fully_typed @trait_module
export e7x1
function e7x1(x::Int)::Int
    y = x > 1 ? 1.5 : x > 0 ? true : x
    return length(string(y))
end
end
""",
 program = raw"""
module E7_ProgX1; using ..E7_X1; main(args::Vector{String}) = e7x1(length(args) + 1); end
""",
 check = (:holds, "E7_X1.e7x1(1) == 4 && E7_X1.e7x1(2) == 3 && E7_X1.e7x1(0) == 1"))
