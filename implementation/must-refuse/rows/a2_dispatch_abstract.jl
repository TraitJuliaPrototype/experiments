# A2 (finding 1, probe A2): dispatch at an owner-only function with a second method at an abstract type. At `T = String`
# `norm1(::AbstractString)` takes the call and returns an `Int`, which is pushed into a `Vector{String}`.
(id = "A2", way = "dispatch: an owner-only helper's second method, at AbstractString", finding = "1 (A2)", expect = :refuse,
 package = raw"""
module MR_PA2
using TraitWorld
@enforce_fully_typed @trait_module
export firsttwice!
norm1(x) = x
norm1(x::AbstractString) = length(x)
function firsttwice!(v::Vector{T})::Vector{T} where {T}
    push!(v, norm1(v[1]))
    return v
end
end
""",
 program = raw"""
module MR_ProgA2; using ..MR_PA2; main(args::Vector{String}) = length(firsttwice!(args)); end
""",
 check = (:fully_typed, :MR_ProgA2))
