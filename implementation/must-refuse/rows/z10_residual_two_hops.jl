# Z10 (the review of FT-S3, hole 5): Z2 with one more hop. A's `unsome10` rests on Base's `something`; B's generic
# `relay10` calls it at its open value (the walk stops at A's declaration and carries nothing); C settles
# `relay10(::S10)` at B's declaration and adds `something(::S10)` returning an `Int`. B's list of residuals must hold
# A's, through `unsome10`, for C's check to discharge it.
(id = "Z10", way = "a residual carried up two hops (through a generic relay)", finding = "FT-S3 review, hole 5", expect = :refuse,
 package = raw"""
module MR_PZ10A
using TraitWorld
@enforce_fully_typed @trait_module
export unsome10
function unsome10(x::T)::T where {T}
    return something(x)
end
end
module MR_PZ10B
using TraitWorld, ..MR_PZ10A
@enforce_fully_typed @trait_module
export relay10
function relay10(x::T)::T where {T}
    return unsome10(x)
end
end
module MR_PZ10C
using TraitWorld, ..MR_PZ10B
@enforce_fully_typed @trait_module
export S10, useit10
struct S10; a::Int; end
Base.something(s::S10) = s.a
useit10(s::S10)::S10 = relay10(s)
end
""",
 check = (:holds, "false"))
