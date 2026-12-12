# D1 (finding 4, probe D; FT-6d's choice 2): a narrowed branch that returns its field. At `T = Wrap` the result is the
# field's declared type `U`, wider than `T`; at run time an `M`.
(id = "D1", way = "rule 10: a narrowed branch returns its field", finding = "4 (D)", expect = :refuse,
 package = raw"""
module MR_OwnD1
using TraitWorld
@enforce_fully_typed @trait_module
export keepd
@declare keepd(x::T)::T where {T}
keepd(x::T) where {T} = x
end
module MR_UnitsD1
using TraitWorld
import ..MR_OwnD1
@enforce_fully_typed @trait_module
abstract type U end
struct M <: U; v::Float64; end
struct Wrap <: U; inner::U; end
MR_OwnD1.keepd(x::T) where {T <: U} = x isa Wrap ? x.inner : x
end
""",
 check = (:holds, "MR_OwnD1.keepd(MR_UnitsD1.Wrap(MR_UnitsD1.M(1.0))) isa MR_UnitsD1.Wrap"))
