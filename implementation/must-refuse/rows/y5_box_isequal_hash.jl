# Y5 (the review of FT-S2, choice 5): `Equatable`'s kept forms open `==` to the object, not `isequal` or `hash`. Julia's
# contract: `isequal(a, b)` implies `hash(a) == hash(b)`; a box and its object are `isequal` with different hashes, and
# two boxes are not `isequal` where their objects are. The row holds where the box agrees with its object.
(id = "Y5", way = "no false answer: Equatable's box hashes and isequals as its object", finding = "FT-S2 review, choice 5", expect = :pass,
 package = raw"""
module MR_PY5
end
""",
 check = (:holds, "let B(x) = Dynamic{Base.Equatable}(x); hash(B(2)) == hash(2) && isequal(B(1), B(1.0)) == isequal(1, 1.0) && haskey(Dict{Any, Int}(B(2) => 1), 2) end"))
