# U13's refusal by the bounds engine, traced (the class of each call: open, traitish, an operation, declared)
using TraitWorld
include_string(Main, raw"""
module MR_PU13
using TraitWorld
@trait_module surface = TraitBase
export sizekind
_k(::TraitBase.IteratorTraits.HasLength)::Int = 1
_k(::TraitBase.IteratorTraits.HasShape)::Int = 2
_k(::TraitBase.IteratorTraits.IsInfinite)::Int = 3
_k(::TraitBase.IteratorTraits.SizeUnknown)::Int = 4
function sizekind(x::T)::Int where {T}
    return _k(Base.IteratorSize(T))
end
end
""")
TraitWorld.Bounds.TRACE[] = true
r = check_bounds(MR_PU13)
for v in r.verdicts, f in v.faults; println("FAULT ", f.kind, ": ", f.what); end
