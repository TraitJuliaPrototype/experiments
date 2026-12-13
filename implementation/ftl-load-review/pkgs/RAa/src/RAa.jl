# RAa (R10, part 4): its own Ma joins RD's RXa; its own method ga(::Ma, ::Any) and RD's ga(::RXa, ::Int) are
# ambiguous at (Ma, Int), a meeting the membership makes.
module RAa
using Traits, RD
struct Ma end
RD.ga(::Ma, ::Any) = :own
Traits.declare_membership(Ma, RD.RXa, @__MODULE__)
end
