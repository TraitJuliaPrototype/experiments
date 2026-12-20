# RM1 (the review of the new engine, 2026-12-20; probe M1 of `../../ne-review/probes.jl`): Julia's result above max_methods (Any) hides a call no method takes. Accepted by the bounds
# engine at ne3 a141563; the program at a type under the bound fails at run time.
(id = "RM1", way = "Julia's result above max_methods (Any) hides a call no method takes", finding = "the review of the new engine, M1", expect = :refuse,
 package = raw"""
module RV_PM1
using TraitWorld
@enforce_fully_typed @trait_module
export rm1, H1m
struct H1m
    u::Union{Char,Float64,Int,String}
end
gsym(s::Symbol) = 1
function rm1(h::H1m)::Int
    return gsym(first(h.u))
end
end
""",
 program = raw"""
module RV_ProgM1; using ..RV_PM1; main(args::Vector{String}) = rm1(H1m(length(args))); end
""",
 check = (:fully_typed, :RV_ProgM1))
