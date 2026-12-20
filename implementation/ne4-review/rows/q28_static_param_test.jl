# Q28 (the review of ne4, 2026-12-20): open issue 324's shape, a test at a static parameter whose branch is wrong at the tested type
(id = "Q28", way = "open issue 324: T === Int at a static parameter, the branch read at the stand-in", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P28
using TraitWorld
@enforce_fully_typed @trait_module
export q28
helper28(x) = 1
helper28(x::Int) = "an int"
function q28(x::T)::Int where {T}
    return T === Int ? helper28(x) : 1
end
end
""",
 program = raw"""
module Q4_ProgQ28; using ..Q4_P28; main(args::Vector{String}) = q28(length(args)); end
""",
 check = (:fully_typed, :Q4_ProgQ28))
