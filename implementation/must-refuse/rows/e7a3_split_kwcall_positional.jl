# E7A3 (stage ne7, finding 349's pattern): a keyword call at a union of tuples, reduce(+, t; init = 0): the tuple of Strings raises a MethodError
(id = "E7A3", way = "a keyword call at a union of tuples, reduce(+, t; init = 0): the tuple of Strings raises a MethodError", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A3
using TraitWorld
@enforce_fully_typed @trait_module
export e7a3
function e7a3(x::Int)::Int
    t = x > 0 ? ("a", "b") : (x, x)
    s = reduce(+, t; init = 0)
    return s isa Int ? s : 0
end
end
""",
 program = raw"""
module E7_ProgA3; using ..E7_A3; main(args::Vector{String}) = e7a3(length(args) + 1); end
""",
 check = (:holds, "try E7_A3.e7a3(1) == 0 catch; false end"),
 deviation = "T-208")
