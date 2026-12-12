# T3 (FT-T1; traits §10.6; open issue 274): a conversion at an open value outside `convert`'s identity and outside
# `ConvertsTo{T}`'s operation lies in no declared signature of `convert` (rule 16): Base's `convert` has no method at
# most types, and its missing method is Julia's failure signal, which the identity's declaration does not hide.
(id = "T3", way = "convert(Float64, x) at an unbounded variable: outside the identity", finding = "FT-T1 (open issue 274)", expect = :refuse,
 reason = "lies in no declared signature of `convert`",
 package = raw"""
module MR_PT3
using TraitWorld
@enforce_fully_typed @trait_module
export tofloat
function tofloat(x::T)::Float64 where {T}
    return convert(Float64, x)
end
end
""",
 program = raw"""
module MR_ProgT3; using ..MR_PT3; main(args::Vector{String}) = tofloat(args) == 0.0 ? 0 : 1; end
""",
 check = (:fully_typed, :MR_ProgT3))
