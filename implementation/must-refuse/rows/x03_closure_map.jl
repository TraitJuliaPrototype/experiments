# X3 (the review of FT-S1): a capturing closure passed to the package's own higher-order function. In `callit`'s frame
# the closure is an argument, no constant: its body is not walked. (A first form through Base's `map` was refused by
# finding 6's `_declared_result`, which says nothing of this row: `logs/rows-fts1-r1.log`.)
(id = "X3", way = "dispatch inside a capturing closure passed to an owner-only function", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX3
using TraitWorld
@enforce_fully_typed @trait_module
export pickm
helper(x) = x
helper(x::Int) = "an int"
callit(f) = f()
function pickm(x::T)::T where {T}
    return callit(() -> helper(x))
end
end
""",
 program = raw"""
module MR_ProgX3; using ..MR_PX3; main(args::Vector{String}) = pickm(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX3))
