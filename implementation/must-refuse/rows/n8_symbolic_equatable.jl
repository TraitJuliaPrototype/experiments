# N8 (FT-T2; traits §10.4): a symbolic `Num` is no `Equatable`: its owner's `@implement Base.Equatable Num` is refused at
# the membership's check, since `==` at two members returns a `Num`, outside the declared `Bool`.
(id = "N8", way = "a symbolic Num (== an expression) declared Equatable", finding = "FT-T2", expect = :refuse,
 package = raw"""
module MR_SymN8
using TraitWorld
struct Num <: Real
    ex::Any
end
Base.:(==)(a::Num, b::Num) = Num(Expr(:call, :(==), a.ex, b.ex))
@implement Base.Equatable Num
end
""")
