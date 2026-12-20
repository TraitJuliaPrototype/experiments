# Q24 (the review of ne4, 2026-12-20): the library unwrap at Any above max_methods: left to dispatch, no fault
(id = "Q24", way = "the library unwrap at Any above max_methods: left to dispatch, no fault", finding = "the review of ne4", expect = :refuse,
 package = raw"""
module Q4_P24
using TraitWorld
@enforce_fully_typed @trait_module
export q24, H24
struct H24
    u::Union{Char,Float64,Int,String}
end
function q24(h::H24)::Int
    unwrap(first(h.u))
    return 1
end
end
""",
 program = raw"""
module Q4_ProgQ24; using ..Q4_P24; main(args::Vector{String}) = q24(H24(length(args))); end
""",
 check = (:fully_typed, :Q4_ProgQ24))
