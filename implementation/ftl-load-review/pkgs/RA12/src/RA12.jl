# RA12 (R12): (a) its own Mpq joins RD's RP and RQ: h2(::RP) and h2(::RQ) are ambiguous at Mpq, a meeting of two
# older methods that no method of RA12 takes part in; (b) its own set XS joins RD's RP3 (a membership the merged rule
# does not walk), with its own h3(::XS) and its own member Mx.
module RA12
using Traits, RD
struct Mpq end
Traits.declare_membership(Mpq, RD.RP, @__MODULE__)
Traits.declare_membership(Mpq, RD.RQ, @__MODULE__)
@trait XS
Traits.declare_membership(XS, RD.RP3, @__MODULE__)
RD.h3(::XS) = :xs
struct Mx end
Traits.declare_membership(Mx, XS, @__MODULE__)
end
