# N1 (FT-T2; traits §14.1, T-199): no false refusal. A `where` variable bounded by a trait with a same-type operation is
# checked at one stand-in under its bound, a member to the compiler: `a + b` at `T <: IntegerLike` is a `T`.
(id = "N1", way = "no false refusal: a + b at two values of T <: IntegerLike, the result a T", finding = "FT-T2 (T-199)", expect = :pass,
 package = raw"""
module MR_PN1
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export addi
function addi(a::T, b::T)::T where {T <: IntegerLike}
    return a + b
end
end
""",
 program = raw"""
module MR_ProgN1; using ..MR_PN1; main(args::Vector{String}) = Int(addi(Int8(1), Int8(length(args)))) + Int(addi(big(2), big(3))); end
""",
 check = (:fully_typed, :MR_ProgN1))
