# F7A (finding 7, probe F; traits §10.4): no false refusal. A `Num <: Real` whose `==` returns an expression is no member
# of `Base.Equatable` (an open abstract type is none), so `==` holds it to the general declaration only: its result
# is a `BoolLike`, which the type declares by joining `BoolLike` with the lifted logic.
(id = "F7A", way = "no false refusal: a Num <: Real whose == returns an expression, a BoolLike", finding = "7 (F)", expect = :pass,
 package = raw"""
module MR_PF7A
using TraitWorld
@enforce_fully_typed @trait_module
export Num
struct Num <: Real; ex::Symbol; end
@implement Base.BoolLike Num
Base.:(==)(a::Num, b::Num)::Num = Num(:eq)
Base.:!(a::Num)::Num = Num(:not)
Base.:&(a::Num, b::Num)::Num = Num(:and)
Base.:|(a::Num, b::Num)::Num = Num(:or)
end
""",
 check = (:holds, "!(MR_PF7A.Num <: Base.Equatable) && (MR_PF7A.Num(:a) == MR_PF7A.Num(:b)) isa Base.BoolLike"))
