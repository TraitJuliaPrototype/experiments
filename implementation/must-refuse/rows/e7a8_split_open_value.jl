# E7A8 (stage ne7, finding 349's pattern): at an open value: push! of a Union{T, String} to a Vector{Int}, the String split raises a MethodError
(id = "E7A8", way = "at an open value: push! of a Union{T, String} to a Vector{Int}, the String split raises a MethodError", finding = "stage ne7, finding 349", expect = :refuse,
 package = raw"""
module E7_A8
using TraitWorld
@enforce_fully_typed @trait_module
export e7a8
function e7a8(x::T, c::Bool)::Int where {T}
    v = Int[]
    y = c ? x : "one"
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module E7_ProgA8; using ..E7_A8; main(args::Vector{String}) = e7a8(length(args), isempty(args)); end
""",
 check = (:holds, "try E7_A8.e7a8(1, false) == 1 catch; false end"))
