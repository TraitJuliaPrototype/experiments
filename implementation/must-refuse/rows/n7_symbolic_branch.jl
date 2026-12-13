# N7 (FT-T2; traits §14.1, "a branch needs a Bool"): N6's control. Generic code that branches on `==` at `T <: Arithmetic`
# is refused: `Arithmetic` leaves equality out, so `==` there is a `BoolLike`, and at a symbolic `Num` the branch raises.
(id = "N7", way = "a branch on == at T <: Arithmetic (a symbolic Num's == is an expression)", finding = "FT-T2", expect = :refuse,
 reason = "a branch needs a `Bool`",
 package = raw"""
module MR_SymN7
using TraitWorld
export Num
struct Num <: Real
    ex::Any
end
Base.:+(a::Num, b::Num) = Num(Expr(:call, :+, a.ex, b.ex))
Base.:-(a::Num, b::Num) = Num(Expr(:call, :-, a.ex, b.ex))
Base.:*(a::Num, b::Num) = Num(Expr(:call, :*, a.ex, b.ex))
Base.zero(::Num) = Num(0)
Base.zero(::Type{Num}) = Num(0)
Base.one(::Num) = Num(1)
Base.oftype(::Num, n::Int) = Num(n)
Base.:(==)(a::Num, b::Num) = Num(Expr(:call, :(==), a.ex, b.ex))
@implement Base.Arithmetic Num
end
module MR_PN7
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export iszeroish
function iszeroish(x::T)::Bool where {T <: Arithmetic}
    if x == zero(x)
        return true
    end
    return false
end
end
""",
 program = raw"""
module MR_ProgN7; using ..MR_PN7, ..MR_SymN7; main(args::Vector{String}) = iszeroish(Num(:x)) ? 1 : 0; end
""",
 check = (:holds, "let P = MR_ProgN7; isfullytyped(fully_typed(P.main, (Vector{String},))) && (P.main(String[]) isa Int) end"))
