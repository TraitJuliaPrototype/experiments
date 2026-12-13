# Probe Q5i: a set and a method of QF's function at it, inserted at this image's activation: its fast path is computed
# by could join, and jl_could_join(Memory{Int}, X) is 0 (never_member).
module QX
using Traits
import QF
@trait X
struct S0 end
Traits.declare_membership(S0, X, @__MODULE__)
QF.f(@nospecialize(x::X)) = :set
end
