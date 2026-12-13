# N2 (FT-T2; traits §14.1, T-199): N1's control. A value of `T <: IntegerLike` added to a value known only by
# `IntegerLike` (another member, possibly of another type) is no call of the same-type operation: refused.
(id = "N2", way = "a + b with a::T (T <: IntegerLike) and b known only by IntegerLike", finding = "FT-T2 (T-199)", expect = :refuse,
 reason = "+(",
 package = raw"""
module MR_PN2
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export mixb
function mixb(a::T, b::IntegerLike)::IntegerLike where {T <: IntegerLike}
    return a + b
end
end
""")
