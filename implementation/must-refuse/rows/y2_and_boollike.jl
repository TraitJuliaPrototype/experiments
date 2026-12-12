# Y2 (the review of FT-S2, choice 2): `&&` on `==` at an unbounded variable, a branch too; at `Missing`.
(id = "Y2", way = "&& on == at an unbounded variable (BoolLike), at Missing", finding = "FT-S2 review, choice 2", expect = :refuse,
 package = raw"""
module MR_PY2
using TraitWorld
@enforce_fully_typed @trait_module
export andeq
function andeq(x::T, y::T)::Bool where {T}
    return x == y && true
end
end
""",
 program = raw"""
module MR_ProgY2; using ..MR_PY2; main(args::Vector{String}) = Int(andeq(missing, missing)) + length(args); end
""",
 check = (:holds, "let P = MR_ProgY2; isfullytyped(fully_typed(P.main, (Vector{String},))) && (P.main(String[]) isa Int) end"))
