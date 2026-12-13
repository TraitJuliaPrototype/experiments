# N6 (FT-T2; traits §10.4, §10.6): a symbolic number. A Symbolics-like `Num <: Real` whose `==` returns an expression is
# an `Arithmetic` (its owner's `@implement`) and no `Equatable`; generic code bounded by `Arithmetic` takes it, and the
# program that calls it at `Num` and at `Int` is fully typed.
(id = "N6", way = "no false refusal: a symbolic Num (== an expression) passes as Arithmetic", finding = "FT-T2", expect = :pass,
 package = raw"""
module MR_SymN6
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
module MR_PN6
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export poly
function poly(x::T)::T where {T <: Arithmetic}
    return x * x + one(x) - zero(x)
end
end
""",
 program = raw"""
module MR_ProgN6; using ..MR_PN6, ..MR_SymN6; main(args::Vector{String}) = (poly(Num(:x)); poly(length(args))); end
""",
 check = (:fully_typed, :MR_ProgN6))
