# P2: no false refusal. An owner-only helper with a second method whose result agrees with the caller's use: the
# narrowed branch is checked and passes.
(id = "P2", way = "no false refusal: a helper's second method that agrees", finding = "1", expect = :pass,
 package = raw"""
module MR_PP2
using TraitWorld
@enforce_fully_typed @trait_module
export describe2
label(x) = "a value"
label(x::Int) = "an int"
function describe2(v::Vector{T})::String where {T}
    return label(v[1])
end
end
""",
 program = raw"""
module MR_ProgP2; using ..MR_PP2; main(args::Vector{String}) = length(describe2([length(args)])); end
""",
 check = (:fully_typed, :MR_ProgP2))
