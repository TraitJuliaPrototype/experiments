# E7A1 (stage ne7, finding 349's pattern): a constructor's convert at a split: a struct of an Int field built from a Union{Int, String}
(id = "E7A1", way = "a constructor's convert at a split: a struct of an Int field built from a Union{Int, String}", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A1
using TraitWorld
@enforce_fully_typed @trait_module
export e7a1, BoxA1
struct BoxA1
    n::Int
end
function e7a1(x::Int)::Int
    y = x > 0 ? "one" : x
    b = BoxA1(y)
    return b.n
end
end
""",
 program = raw"""
module E7_ProgA1; using ..E7_A1; main(args::Vector{String}) = e7a1(length(args) + 1); end
""",
 check = (:holds, "try E7_A1.e7a1(1) == 1 catch; false end"))
