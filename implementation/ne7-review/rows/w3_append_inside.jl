# W3 (the review of ne7, 2026-12-21): `append!(v::Vector{Int}, ["one"])` at concrete types: the no-method call
# (`convert(Int, ::String)`) is at types Julia knows, inside Julia's code, raised on each run that reaches it (a non-empty
# vector), and Julia's result is `Vector{Int}`: no split at the module's call, no `Union{}`
(id = "W3", way = "append! of a Vector{String} to a Vector{Int}: a MethodError inside Julia's loop", finding = "the review of ne7", expect = :refuse,
 package = raw"""
module R7_P3
using TraitWorld
@enforce_fully_typed @trait_module
export w3
function w3(x::Int)::Int
    v = Int[x]
    append!(v, ["one"])
    return length(v)
end
end
""",
 program = raw"""
module R7_ProgW3; using ..R7_P3; main(args::Vector{String}) = w3(length(args)); end
""",
 check = (:holds, "try R7_P3.w3(1) == 2 catch; false end"))
