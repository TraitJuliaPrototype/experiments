# E5C1 (stage ne5, 2026-12-20): Base.promote_op at the open value, compared: inference at the bound, not folded at the stand-in
(id = "E5C1", way = "Base.promote_op at the open value, compared: inference at the bound, not folded at the stand-in", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5C1
using TraitWorld
@enforce_fully_typed @trait_module
export e5c1
g5c(y) = y isa Int ? 1 : 2.0
function e5c1(x::T)::Int where {T}
    return Base.promote_op(g5c, T) === Union{Int, Float64} ? 1 : "an int"
end
end
""",
 program = raw"""
module N5_ProgE5C1; using ..N5_PE5C1; main(args::Vector{String}) = e5c1(length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5C1))
