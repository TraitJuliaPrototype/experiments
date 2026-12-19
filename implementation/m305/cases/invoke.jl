# M3 fails through `invoke`: the deeper member reached by `invoke` of the method at the set.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? invoke(gtwice, Tuple{Grow}, GW(w)) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW(1))
const EXPECT = (value = 2, checked = Any[nest(GW, Int, 1), nest(GW, Int, 2)], unchecked = Any[nest(GW, Int, 3)], left = true)
