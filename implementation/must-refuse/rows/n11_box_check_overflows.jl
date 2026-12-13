# N11 (the Opus review of FT-T2, H2): N9 at `Arithmetic` with `x * x + one(x)`: the program's check overflows the stack in
# the compiler's passes (`adce_pass!`, `iterate_compact`, under `closed_check`) instead of giving a verdict. The row holds
# where the check returns and either refuses or the run returns.
(id = "N11", way = "T <: Arithmetic bound at its kept form: the program's check gives a verdict", finding = "FT-T2 review, H2", expect = :refuse,
 package = raw"""
module MR_PN11
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export poly
function poly(x::T)::T where {T <: Arithmetic}
    return x * x + one(x)
end
end
""",
 program = raw"""
module MR_ProgN11; using ..MR_PN11, TraitWorld
main(args::Vector{String}) = (poly(Dynamic{Arithmetic}(length(args) + 3)); 0)
end
""",
 check = (:holds, "let P = MR_ProgN11; !isfullytyped(fully_typed(P.main, (Vector{String},))) || (try P.main(String[]) isa Int catch; false end) end"))
