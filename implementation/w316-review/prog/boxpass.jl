# w316-review (E-681): the cause of the box passed on being faster on the fix (../../w316/prog/boxcost.jl's `boxpass`).
# `julia boxpass.jl [precheck]`: with `precheck`, GW{Int64}'s membership is used once through a method at the set before
# the timed runs, so its check runs and GW{Int64} joins Grow's candidates whatever the box does. Where the cause is the
# candidates the split has, `next` with `precheck` is as fast as the fix.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
gsz(w::GW) = 2 + (w.x & 1)
@implement Grow GW{P} where {P}
@noinline through(d::Dynamic{Grow}) = gsz(d)
function boxpass(xs)
    s = 0
    for x in xs
        s += through(Dynamic{Grow}(GW(x)))
    end
    return s
end
chk(x::Grow) = 1                                   # a method at the set: a use of the membership
pre = get(ARGS, 1, "") == "precheck"
pre && Base.invokelatest(chk, GW(1))
@noinline function timed(f, xs)
    t0 = time_ns()
    r = f(xs)
    return r, (time_ns() - t0) / 1e6
end
xs = collect(1:10^7)
r, _ = timed(boxpass, xs)
a = @allocated boxpass(xs)
t = minimum(timed(boxpass, xs)[2] for _ in 1:5)
answer = let r = get(TraitWorld._CHECKED, (GW{Int64}, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
cands = ccall(:jl_candidates_of, Any, (Any,), Grow)
println("boxpass: precheck ", pre, "; result ", r, "; allocated ", a, " bytes; min of 5 ", round(t, digits = 3),
        " ms; the answer at GW{Int64}: ", answer, "; candidates of Grow: ", cands)
