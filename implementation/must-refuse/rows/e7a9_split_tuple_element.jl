# E7A9 (stage ne7, finding 349's pattern): a Union{Int, String} inside a tuple argument, reduce(+, (y, 1)): the tuple at String raises a MethodError
(id = "E7A9", way = "a Union{Int, String} inside a tuple argument, reduce(+, (y, 1)): the tuple at String raises a MethodError", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A9
using TraitWorld
@enforce_fully_typed @trait_module
export e7a9
function e7a9(x::Int)::Int
    y = x > 0 ? "one" : x
    s = reduce(+, (y, 1))
    return s isa Int ? s : 0
end
end
""",
 program = raw"""
module E7_ProgA9; using ..E7_A9; main(args::Vector{String}) = e7a9(length(args) + 1); end
""",
 check = (:holds, "try E7_A9.e7a9(1) == 0 catch; false end"))
