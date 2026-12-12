# V2 (finding 4, second bullet; gate n97's `conv`): `Union{}` at the stand-in because a function has no method there.
# In a fully typed module the package check refuses the "no method" (rule 15's stand-in clause): a row that holds.
(id = "V2", way = "rule 10: Union{} at the stand-in, a function with no method there", finding = "4", expect = :refuse,
 package = raw"""
module MR_OwnV2
using TraitWorld
@enforce_fully_typed @trait_module
export conv
function conv end
@declare conv(::Type{T}, x)::T where {T}
end
module MR_PkV2
using TraitWorld
import ..MR_OwnV2
@enforce_fully_typed @trait_module
struct Yours; v::Int; end
MR_OwnV2.conv(::Type{T}, y::Yours) where {T} = convert(T, y)
end
""",
 check = (:holds, "MR_OwnV2.conv(Int, MR_PkV2.Yours(1)) isa Int"))
