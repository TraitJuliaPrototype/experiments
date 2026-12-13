# Probe P8 (rule 8a): an image's set S8 joins the older set X8; patterns bounded by S8 whose bottom instance holds no
# value (H8{Z}, and the kept forms Compiled{Z} and Dynamic{Z}) are members of S8; the older type M8 joins S8. Then
# H8{M8}, Compiled{M8} and Dynamic{M8}, types older than the image whose values older code can hold, are under X8.
module Q8P
using Traits, Q8D
@trait S8
Traits.declare_membership(S8, Q8D.X8, @__MODULE__)
for p in (Q8D.H8{Z} where Z<:S8, Core.Compiled{Z} where Z<:S8, Core.Dynamic{Z} where Z<:S8)
    Traits.declare_membership(p, S8, @__MODULE__)
end
Traits.declare_membership(Q8D.M8, S8, @__MODULE__)
end
