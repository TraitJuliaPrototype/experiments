# E7A4 (stage ne7, finding 349's pattern): a keyword's value a Union{Int, String}, reduce(+, (x, 1); init = y): the String split raises a MethodError
(id = "E7A4", way = "a keyword's value a Union{Int, String}, reduce(+, (x, 1); init = y): the String split raises a MethodError", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A4
using TraitWorld
@enforce_fully_typed @trait_module
export e7a4
function e7a4(x::Int)::Int
    y = x > 0 ? "one" : x
    s = reduce(+, (x, 1); init = y)
    return s isa Int ? s : 0
end
end
""",
 program = raw"""
module E7_ProgA4; using ..E7_A4; main(args::Vector{String}) = e7a4(length(args) + 1); end
""",
 check = (:holds, "try E7_A4.e7a4(1) == 0 catch; false end"))
