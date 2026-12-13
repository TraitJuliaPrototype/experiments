# RA: its own type MA joins RD's sets, with methods of its own at MA (part 4 leaves the membership's walk out).
module RA
using Traits, RD
struct MA end
RD.g(::MA) = :ma
RD.k(::MA) = :ma
Traits.declare_membership(MA, RD.RX, @__MODULE__)
Traits.declare_membership(MA, RD.RY, @__MODULE__)
end
