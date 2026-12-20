# Q20 (the review of ne4, 2026-12-20): an own callee with @nospecializeinfer at the open value
(id = "Q20", way = "an own callee with @nospecializeinfer at the open value", finding = "the review of ne4", expect = :refuse, deviation = "T-204",
 package = raw"""
module Q4_P20
using TraitWorld
@enforce_fully_typed @trait_module
export q20
Base.@nospecializeinfer g20(@nospecialize(y)) = y isa Int ? "an int" : 1
function q20(x::T)::Int where {T}
    return g20(x)
end
end
""",
 program = raw"""
module Q4_ProgQ20; using ..Q4_P20; main(args::Vector{String}) = q20(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ20))
