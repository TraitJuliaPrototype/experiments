# Z1 (FT-S3, the check that stops at a declaration, traits §14.3): a callee's declaration settles a call only where its
# package check passed. Package A is in warn mode and its entry `f` has a fault (a call no method takes at its types);
# package B, in enforce mode, calls `f` at its declared signature. B's check must read `f`'s code (A is not marked as
# passed) and so is refused, or else the program's check finds the fault.
(id = "Z1", way = "a callee whose package check did not pass is not trusted", finding = "FT-S3 (rule 26)", expect = :refuse,
 package = raw"""
module MR_PZ1A
using TraitWorld
@warn_not_fully_typed @trait_module
export f
struct Q; a::Int; end
f(x::Int)::Int = g_z1(Q(x))
g_z1(q::Q) = q.a + undefined_z1(q)
end
module MR_PZ1B
using TraitWorld, ..MR_PZ1A
@enforce_fully_typed @trait_module
export h
h(x::Int)::Int = f(x) + 1
end
""",
 program = raw"""
module MR_ProgZ1; using ..MR_PZ1B; main(args::Vector{String}) = h(length(args)); end
""",
 check = (:fully_typed, :MR_ProgZ1))
