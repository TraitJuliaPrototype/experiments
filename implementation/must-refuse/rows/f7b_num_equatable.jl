# F7B (finding 7; traits §10.4): a type whose `==` returns an expression cannot join `Base.Equatable`: its membership is
# checked against `==`'s declared signature at two members (`Bool`) and refused.
(id = "F7B", way = "a Num whose == returns an expression joins Equatable", finding = "7", expect = :refuse,
 reason = "outside Bool",
 package = raw"""
module MR_PF7B
using TraitWorld
@enforce_fully_typed @trait_module
export Num
struct Num <: Real; ex::Symbol; end
@implement Base.BoolLike Num
Base.:(==)(a::Num, b::Num)::Num = Num(:eq)
@implement Base.Equatable Num
end
""",
 check = (:holds, "!(MR_PF7B.Num <: Base.Equatable)"))
