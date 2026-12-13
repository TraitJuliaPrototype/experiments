# T5 (FT-T1; traits §10.6): a member of `HasTLength` whose `IteratorSize` is `SizeUnknown` is refused at its check: the
# membership promises a finite length in constant time, which Base's trait function denies.
(id = "T5", way = "a HasTLength member whose IteratorSize is SizeUnknown", finding = "FT-T1", expect = :refuse,
 reason = "IteratorSize",
 package = raw"""
module MR_PT5
using TraitWorld
@enforce_fully_typed @trait_module
export Lines
struct Lines; n::Int; end
Base.IteratorSize(::Type{Lines}) = Base.SizeUnknown()
Base.length(l::Lines) = l.n
@implement HasTLength{Int} Lines
end
""",
 check = (:holds, "!(MR_PT5.Lines <: HasTLength)"))
