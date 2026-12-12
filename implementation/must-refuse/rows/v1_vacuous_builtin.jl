# V1 (finding 4, second bullet; finding 2): rule 10 reads `Union{}` at the stand-in as within. The method only raises
# there, at a builtin, and returns outside its declaration at a real type.
(id = "V1", way = "rule 10: Union{} at the stand-in, a builtin that raises there", finding = "4, 2", expect = :refuse,
 package = raw"""
module MR_OwnV1
using TraitWorld
@enforce_fully_typed @trait_module
export firstof
@declare firstof(x::T)::T where {T}
firstof(x::T) where {T} = x
end
module MR_PkV1
using TraitWorld
import ..MR_OwnV1
@enforce_fully_typed @trait_module
abstract type PkT end
struct A <: PkT; v::Int; end
MR_OwnV1.firstof(x::T) where {T <: PkT} = getfield(x, 1)
end
""",
 check = (:holds, "MR_OwnV1.firstof(MR_PkV1.A(1)) isa MR_PkV1.A"))
