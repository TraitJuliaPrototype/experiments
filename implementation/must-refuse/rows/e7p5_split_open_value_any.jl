# E7P5 (stage ne7, finding 349's pattern): at an open value: push! of a Union{T, String} to a Vector{Any}: every split returns
(id = "E7P5", way = "at an open value: push! of a Union{T, String} to a Vector{Any}: every split returns", finding = "stage ne7, finding 349", expect = :pass,
 package = raw"""
module E7_P5
using TraitWorld
@enforce_fully_typed @trait_module
export e7p5
function e7p5(x::T, c::Bool)::Int where {T}
    v = Any[]
    y = c ? x : "one"
    push!(v, y)
    return length(v)
end
end
""",
 program = raw"""
module E7_ProgP5; using ..E7_P5; main(args::Vector{String}) = e7p5(length(args), isempty(args)); end
""",
 check = (:holds, "E7_P5.e7p5(1, false) == 1 && E7_P5.e7p5(1.5, true) == 1"))
