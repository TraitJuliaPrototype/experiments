# T4 (FT-T1; traits §10.6): no false refusal. `convert`'s identity at an unbounded variable is within its declaration;
# the module sees only the surface.
(id = "T4", way = "no false refusal: convert's identity at an unbounded variable", finding = "FT-T1", expect = :pass,
 package = raw"""
module MR_PT4
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export same
function same(x::T)::T where {T}
    return convert(T, x)
end
end
""",
 program = raw"""
module MR_ProgT4; using ..MR_PT4; main(args::Vector{String}) = same(length(args)); end
""",
 check = (:fully_typed, :MR_ProgT4))
