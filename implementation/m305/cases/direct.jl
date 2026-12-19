# M2 holds, then M3 fails: a family whose operation's code, only in a branch never taken, calls a method at the set at a
# member one level deeper (open issue 305's shape, with the deeper member reached only by the member's check).
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
@implement Grow GW{P} where {P}
act() = gtwice(GW(1))
const EXPECT = (value = 2, checked = Any[nest(GW, Int, 1), nest(GW, Int, 2)], unchecked = Any[nest(GW, Int, 3)], left = true)
