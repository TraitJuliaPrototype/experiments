# Probe Q7: a new type under QB0's abstract type joins QA's set: a pair with a new member, not walked by the switch.
module QM0
using Traits
import QA, QB0
struct M <: QB0.AbsOld end
Traits.declare_membership(M, QA.RX, @__MODULE__)
end
