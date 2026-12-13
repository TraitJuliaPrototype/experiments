# RA3 (R6): P6 with g3(::RX3) the only method of g3. Its own M3{T} joins RX3, with its own method g3(::M3).
module RA3
using Traits, RD
struct M3{T} end
RD.g3(::M3) = :m3
Traits.declare_membership(M3, RD.RX3, @__MODULE__)
end
