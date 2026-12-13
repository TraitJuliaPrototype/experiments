# FT-A1 review, probe Q1: an older set with a method compiled once at it (the design's central pattern).
module QA
using Traits
@trait RX
struct S0 end
Traits.declare_membership(S0, RX, @__MODULE__)
g(@nospecialize(x::RX)) = :set
end
