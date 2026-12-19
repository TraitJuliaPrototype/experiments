# The guarantee, a member past the bound that a run uses: `down` goes LEFT levels at run time, a member one level
# deeper at each. Members past the bound are left to dispatch, which checks each at its first use: every member the run
# reaches holds an answer, and the run returns the session's value.
struct GW{P}; x::P; end
gsz(w::GW) = 1
gnext(w::GW) = LEFT[] > 0 ? (LEFT[] -= 1; 1 + down(GW(w))) : 0
@implement Grow GW{P} where {P}
act() = (LEFT[] = 8; down(GW(1)))
const EXPECT = (value = 8, checked = Any[nest(GW, Int, k) for k in 1:9], unchecked = Any[], left = true)
