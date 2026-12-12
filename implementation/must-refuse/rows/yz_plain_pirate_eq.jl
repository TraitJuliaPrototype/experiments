# Y6 (the review of FT-S2): a plain module's `==(::Int, ::String) = missing` breaks `==`'s declaration at two members of
# `Equatable`. Rule 10 does not report it where it is defined (`check_declared` lists an `owner` fault only), and a
# fully typed package bounded by `Equatable` at `Union{Int, String}` raises `TypeError` in its own code. Rule 18: the
# method is reported where it is defined, and the build refuses it where its result is disjoint. The row holds where the
# program's check refuses it, or else the program returns. (Last in the corpus: the pirate stays in the process.)
(id = "Y6", way = "a plain pirate's == on two Equatable members breaks a bounded package", finding = "FT-S2 review, rule 10 on a pirate", expect = :refuse, deviation = "C-184",
 package = raw"""
module MR_PY6
using TraitWorld
@enforce_fully_typed @trait_module
export countsame9
function countsame9(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
    n = 0
    for y in v
        y == x && (n += 1)
    end
    return n
end
end
module MR_PY6pirate
Base.:(==)(a::Int, b::String) = missing
end
""",
 program = raw"""
module MR_ProgY6; using ..MR_PY6; main(args::Vector{String}) = countsame9(Union{Int, String}[1, "a"], "a"); end
""",
 check = (:holds, "let P = MR_ProgY6; !isfullytyped(fully_typed(P.main, (Vector{String},))) || (P.main(String[]) isa Int) end"))
