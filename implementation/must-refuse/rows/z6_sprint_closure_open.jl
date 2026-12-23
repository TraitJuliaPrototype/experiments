# Z6 (the review of FT-S3, hole 1, at an open value): X3's closure, passed to Base's declared `sprint` instead of an
# owner-only function. The walk stops at `sprint` (`_declaration_settles`), so the closure, the module's own code that
# captures the open value, is never walked, and its dispatch on `helper6`'s second method is not narrowed.
# (Since stage chk1 `sprint` is read at the open value, with every method the closure calls under the bound: the package is right,
# each method returns a `String`, and passes. Its twin, where the method at `Int` raises, is a row of chk1's.)
(id = "Z6", way = "dispatch inside a capturing closure passed to a declared function (sprint)", finding = "FT-S3 review, hole 1", expect = :pass, deviation = "T-247",
 package = raw"""
module MR_PZ6
using TraitWorld
@enforce_fully_typed @trait_module
export tag6
helper6(x) = "any"
helper6(x::Int) = "an int"
function tag6(x::T)::String where {T}
    return sprint(io -> print(io, helper6(x)))
end
end
""",
 check = (:holds, "MR_PZ6.tag6(1) == \"an int\" && MR_PZ6.tag6(1.0) == \"any\""))
