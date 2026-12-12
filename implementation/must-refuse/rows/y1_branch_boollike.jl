# Y1 (the review of FT-S2, choice 2): a branch on `==` at an unbounded variable. `==(a, b)::BoolLike` types the call, and
# a branch on a `BoolLike` raises `TypeError` at `Missing` (a member of `BoolLike`) and at any package's `BoolLike` type.
# `Union{Int, Missing}` is a declared type (rule 6), so rule 18 does not make the program answer. The row asks the
# program's check and its run: refused by the package check (a branch needs a `Bool`: bound `T` by `Equatable`, or
# `isequal`), or else the program is fully typed and returns. (`ifelse(x == y, …)` is already refused, rule 13.)
(id = "Y1", way = "a branch on == at an unbounded variable (BoolLike), at Union{Int, Missing}", finding = "FT-S2 review, choice 2", expect = :refuse,
 package = raw"""
module MR_PY1
using TraitWorld
@enforce_fully_typed @trait_module
export countsame7
function countsame7(v::Vector{T}, x::T)::Int where {T}
    n = 0
    for y in v
        if y == x
            n += 1
        end
    end
    return n
end
end
""",
 program = raw"""
module MR_ProgY1; using ..MR_PY1; main(args::Vector{String}) = countsame7(Union{Int, Missing}[1, missing], length(args)); end
""",
 check = (:holds, "let P = MR_ProgY1; isfullytyped(fully_typed(P.main, (Vector{String},))) && (P.main(String[]) isa Int) end"))
