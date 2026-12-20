# E5C2 (stage ne5, 2026-12-20): Core.Compiler.return_type of a tuple type that holds the stand-in
(id = "E5C2", way = "Core.Compiler.return_type of a tuple type that holds the stand-in", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5C2
using TraitWorld
@enforce_fully_typed @trait_module
export e5c2
g5d(y) = y isa Int ? 1 : 2.0
function e5c2(x::T)::Int where {T}
    return Core.Compiler.return_type(Tuple{typeof(g5d), T}) === Union{Int, Float64} ? 1 : "an int"
end
end
""",
 program = raw"""
module N5_ProgE5C2; using ..N5_PE5C2; main(args::Vector{String}) = e5c2(length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5C2))
