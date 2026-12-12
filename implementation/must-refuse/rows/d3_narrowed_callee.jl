# D3 (T-187; finding 4 and the review's §3, choice 3): the type test is in a callee of the same module. Rule 10 narrows
# at the tests of the method's own body only, and passes it.
(id = "D3", way = "rule 10: the narrowing test is in a callee of the same module", finding = "§3 choice 3 (T-187)", expect = :refuse,
 package = raw"""
module MR_OwnD3
using TraitWorld
@enforce_fully_typed @trait_module
export keepc
@declare keepc(x::T)::T where {T}
keepc(x::T) where {T} = x
end
module MR_UnitsD3
using TraitWorld
import ..MR_OwnD3
@enforce_fully_typed @trait_module
abstract type U end
struct M <: U; v::Float64; end
struct Wrap <: U; inner::U; end
inner(x) = x isa Wrap ? x.inner : x
MR_OwnD3.keepc(x::T) where {T <: U} = inner(x)
end
""",
 check = (:holds, "MR_OwnD3.keepc(MR_UnitsD3.Wrap(MR_UnitsD3.M(1.0))) isa MR_UnitsD3.Wrap"))
