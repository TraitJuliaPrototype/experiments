# RAn (R11, part 4): its own Mn joins RD's RXn, with its own method gn(::Mn).
module RAn
using Traits, RD
struct Mn end
RD.gn(::Mn) = :mn
Traits.declare_membership(Mn, RD.RXn, @__MODULE__)
end
