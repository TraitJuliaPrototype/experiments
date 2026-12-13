# RA2: a set of its own, AX, with an older member (Int) and a method of vb at AX (part 2 leaves out the replay of
# vb at AX; part 4 does not apply: Int is not RA2's type).
module RA2
using Traits, RD
@trait AX
RD.vb(::Vector{AX}, ::Int) = :own
Traits.declare_membership(Int, AX, @__MODULE__)
end
