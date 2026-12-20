# RO1 (the review of the new engine, 2026-12-20; probe O1 of `../../ne-review/probes.jl`): Z1's shape with a passing module checked
# between the callee's package and the caller's. The engine keys "a package whose check passed" (`PASSED`) by
# `Base.moduleroot`, which is `Main` for every module defined in a session: the third module's pass marks the first,
# refused, as passed.
(id = "RO1", way = "Z1 with a passing module checked in between: PASSED keyed by moduleroot", finding = "the review of the new engine, O1", expect = :refuse,
 package = raw"""
module RV_PO1A
using TraitWorld
@warn_not_fully_typed @trait_module
export fo
struct Q; a::Int; end
fo(x::Int)::Int = go(Q(x))
go(q::Q) = q.a + undefined_ro1(q)
end
module RV_PO1C
using TraitWorld
@enforce_fully_typed @trait_module
export fc
fc(x::Int)::Int = x + 1
end
module RV_PO1B
using TraitWorld, ..RV_PO1A
@enforce_fully_typed @trait_module
export ho
ho(x::Int)::Int = fo(x) + 1
end
""",
 program = raw"""
module RV_ProgO1; using ..RV_PO1B; main(args::Vector{String}) = ho(length(args)); end
""",
 check = (:fully_typed, :RV_ProgO1))
