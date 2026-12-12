# B2 (finding 5, probe B2's `Units`; finding 4's third bullet): a variable bounded by an abstract type that is no trait,
# checked at one fresh subtype, which takes only the generic method of an owner-only helper.
(id = "B2", way = "an abstract bound: a fresh subtype takes only the helper's generic method", finding = "4, 5 (B2)", expect = :refuse,
 package = raw"""
module MR_OwnB2
using TraitWorld
@enforce_fully_typed @trait_module
export keep
@declare keep(x::T)::T where {T}
keep(x::T) where {T} = x
end
module MR_UnitsB2
using TraitWorld
import ..MR_OwnB2
@enforce_fully_typed @trait_module
abstract type Unit end
struct Meters <: Unit; v::Float64; end
struct Feet <: Unit; v::Float64; end
tom(x) = x
tom(x::Feet) = Meters(x.v / 3.28)
MR_OwnB2.keep(x::T) where {T <: Unit} = tom(x)
end
""",
 check = (:holds, "MR_OwnB2.keep(MR_UnitsB2.Feet(1.0)) isa MR_UnitsB2.Feet"))
