# R1B (the review of ne5, 2026-12-20): R1 with the struct made by `new` in the method itself (no constant propagation
# needed): `:new` of a known struct at constants is Julia's constant, which `holds` does not open
(id = "RV1B", way = "R1 with the struct made by new in the method: a constant holding the stand-in's type object", finding = "the review of ne5", expect = :refuse,
 package = raw"""
module R5_P1B
using TraitWorld
@enforce_fully_typed @trait_module
export r1b
struct Tag1B
    t::Any
end
@eval function r1b(x::T)::Int where {T}
    return $(Expr(:new, :Tag1B, :T)) === $(Expr(:new, :Tag1B, :Int)) ? "an int" : 1
end
end
""",
 program = raw"""
module R5_ProgR1B; using ..R5_P1B; main(args::Vector{String}) = r1b(length(args)); end
""",
 check = (:holds, "try R5_P1B.r1b(1) == 1 catch; false end"))
