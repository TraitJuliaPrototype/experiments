# Y3 (the review of FT-S2, the rule of finding 6 (b) without its condition): Base declares `isless(a, b)::Bool`, but no
# method covers it (no fallback). At an unbounded variable the package check takes the declared result; a program at its
# own struct, a declared type, meets `isless(::P, ::P)`, no method, in the package's code. Refused (an unbounded variable
# calls only a declared signature a method covers, a fallback), or else the program is fully typed.
(id = "Y3", way = "a declared signature no method covers (Base's isless) at an unbounded variable", finding = "FT-S2 review, finding 6 (b)'s fallback", expect = :refuse,
 package = raw"""
module MR_PY3
using TraitWorld
@enforce_fully_typed @trait_module
export smaller
function smaller(x::T, y::T)::T where {T}
    return isless(y, x) ? y : x
end
end
""",
 program = raw"""
module MR_ProgY3; using ..MR_PY3; struct P; a::Int; end; main(args::Vector{String}) = smaller(P(1), P(length(args))).a; end
""",
 check = (:fully_typed, :MR_ProgY3))
