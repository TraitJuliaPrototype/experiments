# What a package's code does with functions, values and types that the session made (E-999). Everything below `using` is session code.
# ARGS[1]: small | real.   Prints: name, first call ms (of it compiling), least of the later calls ms, the sum of the answers.
const PART = ARGS[1]
using Sink
PART == "real" && @eval using OrdinaryDiffEqTsit5, DataFrames
function show_row(name, g)
    a = @timed Base.invokelatest(g); best = Inf; t0 = time()
    for _ in 1:200; b = @elapsed Base.invokelatest(g); best = min(best, b); time() - t0 > 1.0 && break; end
    println(rpad(name, 34), "\t", round(1e3a.time; digits = 1), "\t", round(1e3a.compile_time; digits = 1), "\t", round(1e3best; digits = 4), "\t", a.value)
end
# three ways to write the same right-hand side: typed, a variable that the closure boxes, a global that is no constant
kc = 0.5
typed(u, t) = -0.5 * u
glob(u, t) = -kc * u
boxed = (function () k = 0.4; g = (u, t) -> -k * u; k = 0.5; return g end)()
typed!(d, u, t) = (for i in eachindex(u); d[i] = -0.5 * u[i]; end; nothing)
glob!(d, u, t) = (for i in eachindex(u); d[i] = -kc * u[i]; end; nothing)
boxed! = (function () k = 0.4; g = (d, u, t) -> (for i in eachindex(u); d[i] = -k * u[i]; end; nothing); k = 0.5; return g end)()
struct Disk <: Shape; r::Float64; end
struct Tri <: Shape; b::Float64; h::Float64; end
Sink.area(d::Disk) = 3.0 * d.r^2
Sink.area(t::Tri) = 0.5 * t.b * t.h
struct Bolt <: Sink.Part; w::Float64; end
struct Nut <: Sink.Part; w::Float64; end
Sink.weight(b::Bolt) = b.w; Sink.weight(n::Nut) = 2n.w
if PART == "small"
    v = fill(1.0, 100)
    for (n, f, f!) in (("typed", typed, typed!), ("global", glob, glob!), ("boxed", boxed, boxed!))
        show_row("scalar $n", () -> Sink.euler(f, 1.0, 0.001, 10_000))
        show_row("vector $n", () -> Sink.euler_vec(f, v, 0.001, 1_000))
        show_row("in place $n", () -> Sink.euler!(f!, copy(v), 0.001, 1_000))
        show_row("Any field $n", () -> Sink.run(Sink.AnyProb(f, 1.0), 10_000))
        show_row("Function field $n", () -> Sink.run(Sink.FunProb(f, 1.0), 10_000))
        show_row("Any field, barrier $n", () -> Sink.run_barrier(Sink.AnyProb(f, 1.0), 10_000))
        show_row("callbacks $n", () -> Sink.callbacks(Function[f, f], 1.0, 5_000))
        g = x -> f(x, 0.0); xs = collect(1.0:10_000)
        show_row("predicate $n", () -> Sink.keep(x -> g(x) < -100, xs))
        show_row("map $n", () -> Sink.apply(g, xs))
        show_row("pushed to [] $n", () -> Sink.collect_any(g, xs))
        show_row("zip $n", () -> Sink.rows((x, y) -> g(x) + y, xs, xs))
    end
    anys = Any[isodd(i) ? i : Float64(i) for i in 1:10_000]
    show_row("Vector{Any}: enumerate", () -> Sink.indexed(anys))
    show_row("Vector{Any}: zip", () -> Sink.rows((x, y) -> x + y, anys, anys))
    show_row("Vector{Any}: map", () -> Sink.apply(x -> 2x, anys))
    show_row("Vector{Any}: loop", () -> Sink.keep(x -> x > 5, anys))
    shapes = Shape[i % 3 == 0 ? Square(1.0) : i % 3 == 1 ? Disk(2.0) : Tri(1.0, 2.0) for i in 1:10_000]
    show_row("the session's types in a set", () -> Sink.total(shapes))
    parts = Sink.Part[isodd(i) ? Bolt(1.0) : Nut(1.0) for i in 1:10_000]
    show_row("two methods, both the session's", () -> Sink.weigh(parts))
else
    ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
    odeg!(d, u, p, t) = (d[1] = -kc * u[1]; d[2] = kc * u[1] - 0.1 * u[2]; nothing)
    odeb! = (function () k = 0.4; g = (d, u, p, t) -> (d[1] = -k * u[1]; d[2] = k * u[1] - 0.1 * u[2]; nothing); k = 0.5; return g end)()
    odeo(u, p, t) = [-0.5 * u[1], 0.5 * u[1] - 0.1 * u[2]]
    odeog(u, p, t) = [-kc * u[1], kc * u[1] - 0.1 * u[2]]
    odeob = (function () k = 0.4; g = (u, p, t) -> [-k * u[1], k * u[1] - 0.1 * u[2]]; k = 0.5; return g end)()
    slv(f; kw...) = round(sum(solve(ODEProblem(f, [1.0, 0.0], (0.0, 50.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8, kw...).u[end]); digits = 6)
    for (n, f, fo) in (("typed", ode!, odeo), ("global", odeg!, odeog), ("boxed", odeb!, odeob))
        show_row("solve, in place $n", () -> slv(f)); show_row("solve, out of place $n", () -> slv(fo))
        s = n == "typed" ? typed : n == "global" ? glob : boxed; so = (u, p, t) -> s(u, t)
        show_row("solve, scalar $n", () -> round(solve(ODEProblem(so, 1.0, (0.0, 50.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8).u[end]; digits = 9))
    end
    df = DataFrame(g = repeat(1:100, 200), x = collect(1.0:20_000), a = Any[isodd(i) ? i : Float64(i) for i in 1:20_000])
    gd = groupby(df, :g)
    for (n, f) in (("typed", typed), ("global", glob), ("boxed", boxed))
        show_row("combine by group $n", () -> sum(combine(gd, :x => (x -> sum(y -> f(y, 0.0), x)) => :m).m))
        show_row("ByRow $n", () -> sum(transform(df, :x => ByRow(y -> f(y, 0.0)) => :m).m))
        show_row("filter $n", () -> nrow(filter(:x => (y -> f(y, 0.0) < -100), df)))
        show_row("filter by row $n", () -> nrow(filter(r -> f(r.x, 0.0) < -100, df)))
    end
    show_row("combine, a column of Any", () -> sum(combine(gd, :a => sum => :m).m))
    show_row("sort, a column of Any", () -> sum(sort(df, :a, rev = true).x[1:10]))
end
