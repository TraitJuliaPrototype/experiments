# Probe P5: a pair of an older member and a set new with the image changes code compiled before the image through the
# image's own method at the set. With (B) the method's insertion meets the member; without (B) and without the walk the
# older code would stay. JULIA_MEMBERSHIP_MOVE1: 11 (switch, (B)), 9 (switch without (B)), 7, 0.
#   julia --project=<experiments/implementation> p5.jl
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
using Traits
@eval using P5A, P5C
a0 = Base.invokelatest(P5C.caller, 1)
@eval using P5B
a = Base.invokelatest(P5C.caller, 1); b = Base.invokelatest(P5A.d, 1)
println("P5 move1=", get(ENV, "JULIA_MEMBERSHIP_MOVE1", "default"), ": before caller(1) = $a0; after caller(1) = $a, d(1) = $b (want x, x): stale ", (a !== :x) + (b !== :x))
