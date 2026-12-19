# (from ../m305-review/cases/inl_fault2.jl, the review of stage m305, F2: G at dispatch)
# The guarantee at run time through the call left: as inl_fault, without code_typed or fully_typed before the run, so
# nothing infers `gnext` at GW^2 again at a root. `outer` inlines the code GW^2's check inferred, with the call at GW^3
# left; the run reaches it, and dispatch must check GW^3 at its first use and raise its fault.
struct GW{P}; x::P; end
gsz(w::GW) = 1
@inline gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
gnext(w::GW{GW{GW{Int}}}) = "a String"   # GW^3 fails its check; gtwice does not reach it
@implement Grow GW{P} where {P}
outer(w) = gnext(w) + 0
function act()
    v = gtwice(GW(1))                     # the checks: GW^1, GW^2 (gnext at GW^2 inferred in GW^2's check; GW^3 left)
    println("run of the root: ", v)
    D[] = true
    return Base.invokelatest(outer, GW(GW(1)))
end
const EXPECT = (value = 2, raises = nest(GW, Int, 3), checked = Any[nest(GW, Int, 1), nest(GW, Int, 2)], unchecked = Any[], left = true)
