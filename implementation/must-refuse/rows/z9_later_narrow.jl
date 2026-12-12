# Z9 (the review of FT-S3, hole 4): a later method of a declared function, within its declaration and outside the
# narrowed result the check read. `==` at two `T9`s is declared `BoolLike` (T9 is no member of `Equatable`); the check
# reads the fallback's `Bool` and passes the branch. The owner then adds `==(::T9, ::T9) = missing`: within `BoolLike`,
# so rule 10 passes it, and a declared function is no key of the reach, so `same9` is not checked again.
(id = "Z9", way = "a later method within the declaration, outside the narrowed result (owner's edit)", finding = "FT-S3 review, hole 4", expect = :refuse, deviation = "T-195",
 package = raw"""
module MR_PZ9
using TraitWorld
@enforce_fully_typed @trait_module
export T9, same9
struct T9; a::Int; end
same9(x::T9, y::T9)::Int = (x == y) ? 1 : 0
end
""",
 after = raw"""
Core.eval(MR_PZ9, :(Base.:(==)(a::T9, b::T9) = missing))
""",
 check = (:holds, "false"))
