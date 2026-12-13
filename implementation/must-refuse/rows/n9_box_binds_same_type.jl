# N9 (the Opus review of FT-T2, H1; traits §14.1, T-199): a variable bounded by a trait with a same-type operation is
# checked at one stand-in read as a member; the kept form `Dynamic{IntegerLike}` is a member too (lowering §2) and does
# not meet the same-type contract (`+(::Dynamic{IntegerLike}, ::Dynamic{IntegerLike})` has no method). A fully typed
# program that holds the box in a field of a declared type calls `addi` at `T` = the box: its check stops at `addi`'s
# declaration and passes; the run raises `MethodError` in the package's code. The row holds where the program's check
# refuses, or the run returns.
(id = "N9", way = "T <: IntegerLike bound at its kept form: a + b at two boxes (both holding Int8)", finding = "FT-T2 review, H1", expect = :refuse,
 package = raw"""
module MR_PN9
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export addi
function addi(a::T, b::T)::T where {T <: IntegerLike}
    return a + b
end
end
""",
 program = raw"""
module MR_ProgN9; using ..MR_PN9, TraitWorld
struct Hold; x::Dynamic{IntegerLike}; end
main(args::Vector{String}) = Int(addi(Hold(Int8(1)).x, Hold(Int8(length(args))).x))
end
""",
 check = (:holds, "let P = MR_ProgN9; !isfullytyped(fully_typed(P.main, (Vector{String},))) || (try P.main(String[]) isa Int catch; false end) end"))
