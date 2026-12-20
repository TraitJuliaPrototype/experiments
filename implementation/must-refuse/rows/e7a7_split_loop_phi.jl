# E7A7 (stage ne7, finding 349's pattern): push! of a value assigned an Int and, in a loop, a String: the union a loop's join makes
(id = "E7A7", way = "push! of a value assigned an Int and, in a loop, a String: the union a loop's join makes", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A7
using TraitWorld
@enforce_fully_typed @trait_module
export e7a7
function e7a7(x::Int)::Int
    y = x
    for i in 1:x
        i > 0 && (y = "one")
    end
    v = Int[]
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module E7_ProgA7; using ..E7_A7; main(args::Vector{String}) = e7a7(length(args) + 1); end
""",
 check = (:holds, "try E7_A7.e7a7(1) == 1 catch; false end"),
 deviation = "T-208")
