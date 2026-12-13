# N10 (the Opus review of FT-T2, H1): N9 at `Ordered`. A package's `Ver` joins `Ordered` (its owner's `@implement`); two
# boxes `Dynamic{Ordered}` holding a `Ver` and an `Int` bind `T <: Ordered` at the box; the family's forwarder opens both
# and calls `isless(::Ver, ::Int)`, which has no method. The program's check passes; the run raises in the package's code.
(id = "N10", way = "T <: Ordered bound at its kept form, the boxes holding two members", finding = "FT-T2 review, H1", expect = :refuse,
 package = raw"""
module MR_VerN10
using TraitWorld
export Ver
struct Ver; v::Int; end
Base.isless(a::Ver, b::Ver) = isless(a.v, b.v)
Base.isequal(a::Ver, b::Ver) = a.v == b.v
@implement Base.Order.Ordered Ver
end
module MR_PN10
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export ordd
function ordd(a::T, b::T)::T where {T <: Ordered}
    return isless(a, b) ? b : a
end
end
""",
 program = raw"""
module MR_ProgN10; using ..MR_PN10, ..MR_VerN10, TraitWorld
const B = Dynamic{Ordered}
main(args::Vector{String}) = (ordd(B(Ver(1)), B(length(args))); 0)
end
""",
 check = (:holds, "let P = MR_ProgN10; !isfullytyped(fully_typed(P.main, (Vector{String},))) || (try P.main(String[]) isa Int catch; false end) end"))
