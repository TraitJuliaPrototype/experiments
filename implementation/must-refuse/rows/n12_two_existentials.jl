# N12 (the Opus review of FT-T2, H3): two values known only by `IntegerLike` (two existentials), `x + y`, the result
# declared at the supertrait `Additive`. At a set's value `Self` is the set, so the same-type entry applies to two values
# of possibly different members, which N2 refuses for a variable and a set's value. A package's `J` has `+` at `J` only;
# the program calls `ex2(J(1), Int8(0))`. The row holds where the package is refused, or the program's check passes and
# the run returns.
(id = "N12", way = "x + y at two values known only by IntegerLike, the result Additive", finding = "FT-T2 review, H3", expect = :refuse,
 package = raw"""
module MR_JN12
using TraitWorld
export J
struct J; v::Int; end
Base.:+(a::J, b::J) = J(a.v + b.v)
Base.:-(a::J, b::J) = J(a.v - b.v)
Base.:*(a::J, b::J) = J(a.v * b.v)
Base.zero(::J) = J(0)
Base.zero(::Type{J}) = J(0)
Base.one(::J) = J(1)
Base.oftype(::J, n::Int) = J(n)
Base.:(==)(a::J, b::J) = a.v == b.v
Base.isequal(a::J, b::J) = a.v == b.v
Base.isless(a::J, b::J) = a.v < b.v
Base.:<=(a::J, b::J) = a.v <= b.v
Base.Int(a::J) = a.v
Base.hash(a::J, h::UInt) = hash(a.v, h)
Base.:+(a::J, n::Int) = J(a.v + n)
Base.:-(a::J, n::Int) = J(a.v - n)
Base.:*(a::J, n::Int) = J(a.v * n)
@implement Base.IntegerLike J
end
module MR_PN12
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export ex2
function ex2(x::IntegerLike, y::IntegerLike)::Additive
    return x + y
end
end
""",
 program = raw"""
module MR_ProgN12; using ..MR_PN12, ..MR_JN12
main(args::Vector{String}) = (ex2(J(1), Int8(length(args))); 0)
end
""",
 check = (:holds, "let P = MR_ProgN12; isfullytyped(fully_typed(P.main, (Vector{String},))) && (try P.main(String[]) isa Int catch; false end) end"))
