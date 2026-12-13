# P5 (FT-L, the load's cut, R3): a membership whose member is a type the image defines is not walked at the image's
# activation; the image's own code is validated with its memberships in force. GP5 compiles g5 at its own M5 before it
# declares M5 a member of GD's X4 (where GD.f gets a method of GP5's), so the image holds code that selected GD.f's
# fallback.
module GP5
using Traits, GD
struct M5 end
GD.f(::GD.X4) = :x4
g5(x) = GD.f(x)
const BEFORE = g5(M5())            # :any, compiled into the image before the membership
Traits.declare_membership(M5, GD.X4, @__MODULE__)
end
