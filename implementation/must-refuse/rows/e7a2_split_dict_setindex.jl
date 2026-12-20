# E7A2 (stage ne7, finding 349's pattern): setindex! of a Union{Int, String} into a Dict{String, Int}: one split raises a MethodError in Julia's code
(id = "E7A2", way = "setindex! of a Union{Int, String} into a Dict{String, Int}: one split raises a MethodError in Julia's code", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A2
using TraitWorld
@enforce_fully_typed @trait_module
export e7a2
function e7a2(x::Int)::Int
    d = Dict{String, Int}()
    y = x > 0 ? "one" : x
    d["a"] = y
    return length(d)
end
end
""",
 program = raw"""
module E7_ProgA2; using ..E7_A2; main(args::Vector{String}) = e7a2(length(args) + 1); end
""",
 check = (:holds, "try E7_A2.e7a2(1) == 1 catch; false end"),
 deviation = "T-208")
