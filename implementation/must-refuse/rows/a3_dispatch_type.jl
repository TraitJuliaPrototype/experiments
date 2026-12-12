# A3 (finding 1, a reasoned case): dispatch at an owner-only function called with the variable's type, `g(::Type{T})`
# beside `g(::Type{Int})`.
(id = "A3", way = "dispatch: an owner-only function at Type{T}, a second method at Type{Int}", finding = "1 (reasoned)", expect = :refuse,
 package = raw"""
module MR_PA3
using TraitWorld
@enforce_fully_typed @trait_module
export width
g(::Type{T}) where {T} = 0
g(::Type{Int}) = "an int"
function width(v::Vector{T})::Int where {T}
    return g(T)
end
end
""",
 program = raw"""
module MR_ProgA3; using ..MR_PA3; main(args::Vector{String}) = width([length(args)]); end
""",
 check = (:fully_typed, :MR_ProgA3))
