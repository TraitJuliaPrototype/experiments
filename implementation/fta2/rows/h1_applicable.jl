# H1 (E-645, written for move 2's probe: the corpus had no row for a test by methods): `applicable` decides a branch. At
# the stand-in no method of `helper` takes the value, so the branch that calls it is dead there; at `T = Int` it runs,
# and its `String` is converted to `T`.
(id = "H1", way = "a test by methods: applicable(helper, x) decides a branch", finding = "E-645", expect = :refuse,
 package = raw"""
module MR_PH1
using TraitWorld
@enforce_fully_typed @trait_module
export pickh
helper(x::Int) = "an int"
function pickh(x::T)::T where {T}
    return applicable(helper, x) ? helper(x) : x
end
end
""",
 program = raw"""
module MR_ProgH1; using ..MR_PH1; main(args::Vector{String}) = pickh(length(args)); end
""",
 check = (:fully_typed, :MR_ProgH1))
