# E (finding 2, probe E): a builtin that raises at the stand-in, which has no field, and returns at the bound.
(id = "E", way = "a builtin that raises at the stand-in: getfield(x, 1)", finding = "2 (E)", expect = :refuse,
 package = raw"""
module MR_PE
using TraitWorld
@enforce_fully_typed @trait_module
export firstf
only_this(a::Int, b::String) = 1
function firstf(x::T)::Int where {T}
    y = getfield(x, 1)
    return only_this(y, y)
end
end
""",
 program = raw"""
module MR_ProgE; using ..MR_PE; main(args::Vector{String}) = firstf((length(args), 2)); end
""",
 check = (:fully_typed, :MR_ProgE))
