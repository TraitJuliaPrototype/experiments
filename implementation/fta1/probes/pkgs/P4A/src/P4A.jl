# Probe 4 as images, the later image: its own type, a subtype of the older abstract type, joins the older set. A pair with a
# new member: the switch does not walk it.
module P4A
using Traits, P4D
struct M <: P4D.AbsOld end
Traits.declare_membership(M, P4D.RX, @__MODULE__)
end
