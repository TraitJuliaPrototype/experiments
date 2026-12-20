# E5F1 (stage ne5, 2026-12-20): no false refusal: a struct of the module built at the open type, its field read
(id = "E5F1", way = "no false refusal: a struct of the module built at the open type, its field read", finding = "stage ne5", expect = :pass,
 package = raw"""
module N5_PE5F1
using TraitWorld
@enforce_fully_typed @trait_module
export e5f1
struct Box5{T}
    v::T
end
mk5(x::T) where {T} = Box5{T}(x)
function e5f1(x::T)::T where {T}
    return mk5(x).v
end
end
""",
 program = raw"""
module N5_ProgE5F1; using ..N5_PE5F1; main(args::Vector{String}) = e5f1(length(args)) == 0 ? 0 : 1; end
""",
 check = (:fully_typed, :N5_ProgE5F1))
