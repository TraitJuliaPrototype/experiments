# D2 (finding 4, probe D): a narrowed branch that returns a value of another type under the bound.
(id = "D2", way = "rule 10: a narrowed branch returns another type", finding = "4 (D)", expect = :refuse,
 package = raw"""
module MR_OwnD2
using TraitWorld
@enforce_fully_typed @trait_module
export keepe
@declare keepe(x::T)::T where {T}
keepe(x::T) where {T} = x
end
module MR_UnitsD2
using TraitWorld
import ..MR_OwnD2
@enforce_fully_typed @trait_module
abstract type U end
abstract type Imp <: U end
struct M <: U; v::Float64; end
struct F <: Imp; v::Float64; end
MR_OwnD2.keepe(x::T) where {T <: U} = x isa Imp ? (time() > 0.0 ? M(1.0) : x) : x
end
""",
 check = (:holds, "MR_OwnD2.keepe(MR_UnitsD2.F(1.0)) isa MR_UnitsD2.F"))
