# V6 (the review of ne6, 2026-12-20): the stand-in's type object only in a field of a `PartialStruct` (`Tag6(T, n)`, `n`
# not a constant), compared by `===`: the row of the review's own control of the tripwire (`ctl_lat.jl`)
(id = "V6", way = "the type object in a PartialStruct's field only (Tag6(T, n)), compared by ===", finding = "the review of ne6", expect = :refuse,
 package = raw"""
module R6_P6
using TraitWorld
@enforce_fully_typed @trait_module
export v6
struct Tag6
    t::Any
    n::Int
end
function v6(x::T, n::Int)::Int where {T}
    return Tag6(T, n) === Tag6(Int, n) ? "an int" : 1
end
end
""",
 program = raw"""
module R6_ProgV6; using ..R6_P6; main(args::Vector{String}) = v6(length(args), 1); end
""",
 check = (:holds, "try R6_P6.v6(1, 1) == 1 catch; false end"))
