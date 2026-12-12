# X5 (the review of FT-S1): `invoke` is a builtin; the walk skips every builtin after the raise test, so the invoked
# method's body (and the dispatch in it) is not walked.
(id = "X5", way = "dispatch below an invoke", finding = "FT-S1 review", expect = :refuse,
 package = raw"""
module MR_PX5
using TraitWorld
@enforce_fully_typed @trait_module
export picki
inner(x) = x
inner(x::Int) = "an int"
outer(x) = inner(x)
function picki(x::T)::T where {T}
    return invoke(outer, Tuple{Any}, x)
end
end
""",
 program = raw"""
module MR_ProgX5; using ..MR_PX5; main(args::Vector{String}) = picki(length(args)); end
""",
 check = (:fully_typed, :MR_ProgX5))
