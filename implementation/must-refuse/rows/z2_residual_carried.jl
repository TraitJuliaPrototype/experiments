# Z2 (FT-S3, traits §14.3, rule 19): a call settled at a checked package's declaration keeps the callee's residuals as the
# caller's obligations. A's generic `unsome` rests on Base's `something` (rule 14's residual, T-193); B settles
# `unsome(::S)` at A's declaration and adds `something(::S)` returning an `Int` for its own `S`: the second net refuses B
# (A's entry at `S` returns outside `S`), or else the program's check finds it.
(id = "Z2", way = "a residual of a settled callee carried up (the second net at a settled call)", finding = "FT-S3 (rule 26)", expect = :refuse,
 package = raw"""
module MR_PZ2A
using TraitWorld
@enforce_fully_typed @trait_module
export unsome2
function unsome2(x::T)::T where {T}
    return something(x)
end
end
module MR_PZ2B
using TraitWorld, ..MR_PZ2A
@enforce_fully_typed @trait_module
export S2, useit
struct S2; a::Int; end
Base.something(s::S2) = s.a
useit(s::S2)::S2 = unsome2(s)
end
""",
 program = raw"""
module MR_ProgZ2; using ..MR_PZ2B; main(args::Vector{String}) = useit(S2(length(args))).a; end
""",
 check = (:fully_typed, :MR_ProgZ2))
