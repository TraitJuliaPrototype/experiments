# T2 (FT-T1; traits §10.6; T-193): X15 in a module restricted to the surface. `IteratorSize` is declared with its small
# union (`Union{HasLength, HasShape, IsInfinite, SizeUnknown}`), so at the stand-in its call has the declared result and
# the package's two methods are a case analysis over it: at `HasShape` the second runs, and `only_int` has no method at
# the open value. Refused by the package check (no longer by a branch that folds at the stand-in).
(id = "T2", way = "Base's trait function, declared: a case analysis over its values", finding = "FT-T1 (T-193 for code in the surface)", expect = :refuse,
 reason = "only_int",
 package = raw"""
module MR_PT2
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export countit
only_int(a::Int)::Int = a
_len(::Base.HasLength, x)::Int = 1
_len(::Base.IteratorSize, x)::Int = only_int(x)
function countit(x::T)::Int where {T}
    return _len(Base.IteratorSize(T), x)
end
end
""",
 program = raw"""
module MR_ProgT2; using ..MR_PT2; main(args::Vector{String}) = countit(s for s in args); end
""",
 check = (:fully_typed, :MR_ProgT2))
