# RDn (R11): RD's OldN joins RD's RXn, before the image RAn (a member whose call makes the cache entry at RXn).
module RDn
using Traits, RD
Traits.declare_membership(RD.OldN, RD.RXn, @__MODULE__)
end
