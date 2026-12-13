# N4 (FT-T2; traits §10.6): no false refusal. `isless` at two values of `T <: Comparable` is the order's operation (and a
# declared function of Base's): a `Bool`, served by the member's own method.
(id = "N4", way = "no false refusal: isless at two values of T <: Comparable in a branch", finding = "FT-T2", expect = :pass,
 package = raw"""
module MR_PN4
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export larger
function larger(a::T, b::T)::T where {T <: Comparable}
    return isless(a, b) ? b : a
end
end
""",
 program = raw"""
module MR_ProgN4; using ..MR_PN4; main(args::Vector{String}) = larger(length(args), 3) + Int(larger(1//2, 3//4) > 0); end
""",
 check = (:fully_typed, :MR_ProgN4))
