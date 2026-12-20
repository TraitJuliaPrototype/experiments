# E5A3 (stage ne5, 2026-12-20): a stand-in's type object given as an argument and called as a constructor
(id = "E5A3", way = "a stand-in's type object given as an argument and called as a constructor", finding = "stage ne5", expect = :refuse,
 package = raw"""
module N5_PE5A3
using TraitWorld
@enforce_fully_typed @trait_module
export e5a3
function e5a3(::Type{T}, n::Int)::Int where {T}
    T(n)
    return 1
end
end
""",
 program = raw"""
module N5_ProgE5A3; using ..N5_PE5A3; main(args::Vector{String}) = e5a3(String, length(args)); end
""",
 check = (:fully_typed, :N5_ProgE5A3))
