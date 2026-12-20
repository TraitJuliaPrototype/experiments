# E5F2 (stage ne5, 2026-12-20): no false refusal: a settled own call at a struct family's UnionAll (HasShape{N})
(id = "E5F2", way = "no false refusal: a settled own call at a struct family's UnionAll (HasShape{N})", finding = "stage ne5", expect = :pass,
 package = raw"""
module N5_PE5F2
using TraitWorld
@enforce_fully_typed @trait_module
export e5f2
k5(::Base.HasLength) = 1
k5(::Base.HasShape) = 2
k5(::Base.IsInfinite) = 3
k5(::Base.SizeUnknown) = 4
function e5f2(x::T)::Int where {T}
    return k5(Base.IteratorSize(T))
end
end
""",
 program = raw"""
module N5_ProgE5F2; using ..N5_PE5F2; main(args::Vector{String}) = e5f2(args) == 2 ? 0 : 1; end
""",
 check = (:fully_typed, :N5_ProgE5F2))
