# E7A5 (stage ne7, finding 349's pattern): push! of a Union{Int, String, Symbol} to a Vector{Int}: two of three splits raise a MethodError
(id = "E7A5", way = "push! of a Union{Int, String, Symbol} to a Vector{Int}: two of three splits raise a MethodError", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A5
using TraitWorld
@enforce_fully_typed @trait_module
export e7a5
function e7a5(x::Int)::Int
    v = Int[]
    y = x > 1 ? "two" : x > 0 ? :one : x
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module E7_ProgA5; using ..E7_A5; main(args::Vector{String}) = e7a5(length(args) + 1); end
""",
 check = (:holds, "try E7_A5.e7a5(1) == 1 catch; false end"),
 deviation = "T-208")
