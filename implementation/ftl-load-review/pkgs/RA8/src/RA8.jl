# RA8 (R8, part 4): its own M8{T} joins RD's RX8, with two methods of its own; g8(::M8) meets g8(::M8{Int}), so it
# carries no fast path, and a lookup at M8{Float64} does not stop at it.
module RA8
using Traits, RD
struct M8{T} end
RD.g8(::M8) = :m8
RD.g8(::M8{Int}) = :m8int
Traits.declare_membership(M8, RD.RX8, @__MODULE__)
end
