# Y4 (the review of FT-S2): a package's own declared signature with an untyped argument that no method covers,
# `@declare tagp(x)::String` beside `tagp(x::Int)`, called at another package's unbounded variable. Refused (at the
# declaration, or at the call), or else the program at `String` is fully typed.
(id = "Y4", way = "a package's declared signature no method covers, at an unbounded variable", finding = "FT-S2 review, finding 6 (b)'s fallback", expect = :refuse,
 package = raw"""
module MR_PY4a
using TraitWorld
@enforce_fully_typed @trait_module
export tagp
@declare tagp(x)::String
tagp(x::Int) = "an int"
end
module MR_PY4
using TraitWorld
@enforce_fully_typed @trait_module
export tagfirst
function tagfirst(v::Vector{T})::String where {T}
    return Main.MR_PY4a.tagp(v[1])
end
end
""",
 program = raw"""
module MR_ProgY4; using ..MR_PY4; main(args::Vector{String}) = length(tagfirst(["a", args...])); end
""",
 check = (:fully_typed, :MR_ProgY4))
