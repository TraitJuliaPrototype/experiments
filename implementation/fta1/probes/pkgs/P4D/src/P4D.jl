# The Fable review's probe 4 as images (§4.2), the earlier image: an older set, an older closed abstract type, a method
# compiled once at the set and a method at the abstract type.
module P4D
using Traits
abstract type AbsOld end
@trait RX
struct S0 end
Traits.declare_membership(S0, RX, @__MODULE__)
g(@nospecialize(x::RX)) = :set
g(@nospecialize(x::AbsOld)) = :abs
# a method at the abstract type and an argument a later member's set meets: ambiguous at such a member (§4.2, reasoned)
k(@nospecialize(a::AbsOld), b) = :abs
k(::RX, ::Int) = :set
end
