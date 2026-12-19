# (from ../m305-review/cases/inl_ok2.jl, the review of stage m305, F2: G at dispatch, no fault; its header's last clause is inl_fault2's)
# The control of inl_fault2 with no fault: the run returns 2 + 0 through the call left, without code_typed or fully_typed before the run, so
# nothing infers `gnext` at GW^2 again at a root. `outer` inlines the code GW^2's check inferred, with the call at GW^3
# left; the run reaches it, and dispatch must check GW^3 at its first use and raise its fault.
struct GW{P}; x::P; end
gsz(w::GW) = 1
@inline gnext(w::GW) = D[] ? gtwice(GW(w)) : 0

@implement Grow GW{P} where {P}
outer(w) = gnext(w) + 0
function act()
    v = gtwice(GW(1))                     # the checks: GW^1, GW^2 (gnext at GW^2 inferred in GW^2's check; GW^3 left)
    println("run of the root: ", v)
    D[] = true
    return Base.invokelatest(outer, GW(GW(1)))
end
const EXPECT = (value = 2, checked = Any[nest(GW, Int, 1), nest(GW, Int, 2), nest(GW, Int, 3)], unchecked = Any[], left = true)
