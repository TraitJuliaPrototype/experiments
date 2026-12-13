# Probe Q1: a new type under QB's abstract type joins QA's older set. The pair has a new member: the switch does not
# walk it.
module QM
using Traits
import QA, QB
struct M <: QB.AbsOld end
Traits.declare_membership(M, QA.RX, @__MODULE__)
end
