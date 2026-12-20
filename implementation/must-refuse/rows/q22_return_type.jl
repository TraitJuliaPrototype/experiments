# Q22 (the review of ne4, 2026-12-20): Core.Compiler.return_type at the open value, compared: inference reflected at the stand-in
(id = "Q22", way = "Core.Compiler.return_type at the open value, compared: inference reflected at the stand-in", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P22
using TraitWorld
@enforce_fully_typed @trait_module
export q22
g22(y) = y isa Int ? 1 : 2.0
function q22(x::T)::Int where {T}
    return Core.Compiler.return_type(g22, Tuple{T}) === Union{Int, Float64} ? 1 : "an int"
end
end
""",
 program = raw"""
module Q4_ProgQ22; using ..Q4_P22; main(args::Vector{String}) = q22(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ22))
