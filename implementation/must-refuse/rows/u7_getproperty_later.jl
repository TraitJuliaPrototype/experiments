# U7 (the review of FT-T1; traits §10.5, rule 19): field access is syntax in the surface at a type whose `getproperty` is
# Julia's default. The type's owner, a plain package, adds its own `getproperty` after the fully typed module's end: the
# module's `p.x + 1` then meets a `String`. Rule 19's net: the edit checks the entries again, or is reported, or the
# program's check finds it.
(id = "U7", way = "the type's owner adds getproperty after a fully typed module read p.x", finding = "FT-T1 review", expect = :report,
 report = "MR_PU7",
 package = raw"""
module MR_PU7Q
export PtU7
struct PtU7; x::Int; end
end
module MR_PU7
using TraitWorld, ..MR_PU7Q
@enforce_fully_typed @trait_module surface = TraitBase
export nextx
nextx(p::PtU7)::Int = p.x + 1
end
""",
 after = raw"""
@eval MR_PU7Q Base.getproperty(p::PtU7, s::Symbol) = s === :x ? "x" : getfield(p, s)
""",
 program = raw"""
module MR_ProgU7; using ..MR_PU7, ..MR_PU7Q; main(args::Vector{String}) = nextx(PtU7(length(args))); end
""",
 check = (:fully_typed, :MR_ProgU7))
