# N3 (FT-T2; traits §14.1, T-199): N1's control. Two variables, each bounded by `IntegerLike`, are two types: their sum is
# no call of the same-type operation (`Int8(1) + big(2)` is no `Int8`).
(id = "N3", way = "a + b with a::T, b::S, both bounded by IntegerLike, the result declared T", finding = "FT-T2 (T-199)", expect = :refuse,
 reason = "+(",
 package = raw"""
module MR_PN3
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export twovars
function twovars(a::T, b::S)::T where {T <: IntegerLike, S <: IntegerLike}
    return a + b
end
end
""",
 program = raw"""
module MR_ProgN3; using ..MR_PN3; main(args::Vector{String}) = Int(twovars(Int8(1), big(200))); end
""",
 check = (:holds, "let P = MR_ProgN3; isfullytyped(fully_typed(P.main, (Vector{String},))) && (P.main(String[]) isa Int) end"))
