# RW1 (the review of the new engine, 2026-12-20; probe W1 of `../../ne-review/probes.jl`): one module checked, then
# checked again in a later world with nothing of it changed (an unrelated method defined between). At ne3 a141563 the
# second check accepted it: a narrowed arm's fresh stand-in, kept in a table across worlds, was not a stand-in of the
# later world. The module has no fully typed mode (nothing checks it at its end); the row's expression checks it twice
# with the engine the process runs (`check_bounds` where the bounds engine is switched on, else `check_fully_typed`) and
# holds where the second check refuses. `w1(1)` raises.
(id = "RW1", way = "the same module checked again in a later world (an arm's fresh stand-in kept across worlds)", finding = "the review of the new engine, W1", expect = :refuse,
 package = raw"""
module RV_PW1
using TraitWorld
@trait_module
export w1
gw(x, y) = 1
gw(x::Real, y::Real) = x isa Int ? "an int" : 2
function w1(x::T)::Int where {T}
    return gw(x, x)
end
end
""",
 check = (:holds, raw"""
let bounds = isdefined(TraitWorld, :check_bounds) && TraitWorld.Bounds.use_bounds(),
    refuses(M) = bounds ? !TraitWorld.Bounds.passes(TraitWorld.check_bounds(M)) : !isfullytyped(check_fully_typed(M))
    first = Base.invokelatest(refuses, RV_PW1)
    Core.eval(Main, :(__rv_w1_unrelated() = 1))
    first && Base.invokelatest(refuses, RV_PW1)
end
"""))
