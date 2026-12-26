# E-1012: the entries of comp's packages, and TraitArrayTools' `linear_at`, that the second reading refuses, called at a union: what the rule refuses
# that works today. A row per call: entry, union, what it gives; with `ASK=1` what the other rule says of it (at_types.jl).    julia calls_refused.jl
using RingBuffers, SortedMaps, Uncertain, Numerics
const ASK = get(ENV, "ASK", "") == "1"; ASK && include("at_types.jl")
const RB = RingBuffers; const SM = SortedMaps; const UC = Uncertain; const NU = Numerics; const FF = Union{Float64,Float32}; const MF = Union{Missing,Float64}; const IS = Union{Int,String}
line(s) = first(replace(s, r"\s+" => " ", "Uncertain." => "", "Numerics." => "", "SortedMaps." => ""), 200)
function c(name, U, f, args...)
    r = try x = Base.invokelatest(f, args...); string(typeof(x), " ", x isa Number ? round(Float64(x); digits = 5) : repr(x)) catch e; string("RAISES ", typeof(e), " ", e isa MethodError ? string(e.f, " ", typeof(e.args)) : first(sprint(showerror, e), 80)) end
    a = ASK ? Base.invokelatest(AtTypes.build, Tuple{typeof(f), map(x -> x isa Type ? Type{x} : typeof(x), args)...}) : ("", "")
    println("CALL\t", name, "\t", U, "\t", line(r), "\t", a[1], "\t", line(a[2])); flush(stdout)
end
let v = FF[1.5, 2.5f0, 4.0, 3f0], w = FF[2f0, 1.0, 3.5, 0.5f0], xs = [0.0, 1.0, 2.0, 3.0], n(name, f, a...) = c("Numerics.$name", FF, f, a...)
    n("mean", NU.mean, v); n("mean(f, items)", NU.mean, abs, v); n("var", NU.var, v); n("std", NU.std, v); n("quantile", NU.quantile, v, 0.3); n("median", NU.median, v); n("standardize!", NU.standardize!, copy(v)); n("rollingmean", NU.rollingmean, v, 2)
    n("linefit(T, T)", NU.linefit, v, w); n("linefit(Float64, T)", NU.linefit, xs, w); n("linefit(Int, T)", NU.linefit, [0, 1, 2, 3], w); n("trapezoid", NU.trapezoid, xs, v)
    n("rk4step", NU.rk4step, (u, t) -> FF[-x for x in u], v, 0.0, 0.1); n("integrate", (g, u) -> length(NU.integrate(g, u, (0.0, 1.0); steps = 3)), (u, t) -> FF[-x for x in u], v)
end
for (U, v) in ((MF, MF[1.5, missing, 2.5]), (IS, IS[1, "x", 2]))
    n(name, f, a...) = c(name, U, f, a...); m() = SM.SortedMap{Int,U}(Pair{Int,U}[k => x for (k, x) in enumerate(v)])
    n("RingBuffers.rolling", RB.rolling, w -> w[1], v, 2); n("SortedMaps.get!(m, k, d)", (m, k, d) -> (get!(m, k, d); collect(values(m))), m(), 9, v[2]); n("SortedMaps.show", m -> sprint(show, m), m())
end
