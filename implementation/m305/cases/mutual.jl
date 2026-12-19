# M4 fails: a recursion through two families, each a level deeper: the edge from one family to the other repeats on
# the chain, and the member is compared with the member of its family where the edge stood before.
struct GW{P}; x::P; end
struct HW{P}; x::P; end
gsz(::GW) = 1
gsz(::HW) = 1
gnext(w::GW) = D[] ? gtwice(HW(w)) : 0
gnext(h::HW) = D[] ? gtwice(GW(h)) : 0
@implement Grow GW{P} where {P}
@implement Grow HW{P} where {P}
act() = gtwice(GW(1))
const EXPECT = (value = 2, checked = Any[GW{Int}, HW{GW{Int}}, GW{HW{GW{Int}}}], unchecked = Any[HW{GW{HW{GW{Int}}}}],
                left = true)
