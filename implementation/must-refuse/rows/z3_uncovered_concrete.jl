# Z3 (FT-S3, traits §14.3, rule 15): the check stops at a declaration only where a method covers the call. Base declares
# `isless(a, b)::Bool`, and no method takes two values of the module's own struct: at those concrete types the call is
# inferred and its "no method" refused, not settled at `Bool`.
(id = "Z3", way = "a declared signature no method covers, at concrete types (Base's isless)", finding = "FT-S3 (rule 26)", expect = :refuse,
 package = raw"""
module MR_PZ3
using TraitWorld
@enforce_fully_typed @trait_module
export P3, smaller3
struct P3; a::Int; end
smaller3(x::P3, y::P3)::P3 = isless(y, x) ? y : x
end
""",
 program = raw"""
module MR_ProgZ3; using ..MR_PZ3; main(args::Vector{String}) = smaller3(P3(1), P3(length(args))).a; end
""",
 check = (:fully_typed, :MR_ProgZ3))
