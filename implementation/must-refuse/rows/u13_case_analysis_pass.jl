# U13 (the review of FT-T1; traits §10.6): no false refusal. A case analysis over every value of `IteratorSize`'s declared
# union, each branch a method of the package's own, in a module restricted to the surface. (The values are named
# qualified: `TraitBase.IteratorTraits.HasLength`, since BaseTraits' `HasLength` takes the bare name.)
(id = "U13", way = "no false refusal: a complete case analysis over IteratorSize's union", finding = "FT-T1 review", expect = :pass,
 package = raw"""
module MR_PU13
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export sizekind
_k(::TraitBase.IteratorTraits.HasLength)::Int = 1
_k(::TraitBase.IteratorTraits.HasShape)::Int = 2
_k(::TraitBase.IteratorTraits.IsInfinite)::Int = 3
_k(::TraitBase.IteratorTraits.SizeUnknown)::Int = 4
function sizekind(x::T)::Int where {T}
    return _k(Base.IteratorSize(T))
end
end
""",
 program = raw"""
module MR_ProgU13; using ..MR_PU13; main(args::Vector{String}) = sizekind(args) == 2 ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgU13))
