# RA9 (R9, part 2): a set of its own, AX9, with the older member Int, and two methods of vb9 at it at concrete types:
# before the membership neither meets RD's vb9(::Vector{T}, ::T) (Int is no member of AX9 yet), and AX9 stands only
# in an invariant place, so the walk of Int in AX9 does not replay them; only the replay of vb9 at AX9 (part 2's)
# records that they meet. vb9(::Vector{AX9}, ::Union{Int,Int8}) meets the one at Int8, so it carries no fast path.
# Part 4 does not apply (Int is not RA9's type).
module RA9
using Traits, RD
@trait AX9
RD.vb9(::Vector{AX9}, ::Union{Int,Int8}) = :u
RD.vb9(::Vector{AX9}, ::Int8) = :int8
Traits.declare_membership(Int, AX9, @__MODULE__)
end
