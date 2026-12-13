# P6 (FT-L, the load's cut): dispatch's own state after a membership the activation does not walk. GP6's own type M6
# joins GD's X6, at which GD.h has a method; GP6 gives h a method at M6. The membership makes h(::M6) meet h(::X6),
# which a replay records (interferences, the fast path of a method that is the only one at its signature).
module GP6
using Traits, GD
struct M6{T} end
GD.h(::M6) = :m6
Traits.declare_membership(M6, GD.X6, @__MODULE__)
end
