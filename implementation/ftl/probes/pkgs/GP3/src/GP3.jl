# P3: an image's set S with a method at it, 40 patterns bounded by S as members of S, and Int a member of S.
# At activation only Int's walk reaches B_k{Int} (through the patterns bounded by S, at most 32 entries).
module GP3
using Traits, GD
@trait S
GD.f(::S) = :s
const ORDER = get(ENV, "GP3_ORDER", "patterns-first")
ORDER == "member-first" && Traits.declare_membership(Int, S, @__MODULE__)
for k in 1:40
    B = getfield(GD, Symbol(:B, k))
    Traits.declare_membership(B{Z} where Z<:S, S, @__MODULE__)
end
ORDER == "member-first" || Traits.declare_membership(Int, S, @__MODULE__)
end
