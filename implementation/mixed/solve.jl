# E-999: is what a typed solve loses under facts a cost per call or per step?  First call with what it compiles, then the least time for longer spans.
using OrdinaryDiffEqTsit5
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
sca(u, p, t) = -0.5 * u * cos(t)
run1(T) = solve(ODEProblem(ode!, [1.0, 0.0], (0.0, T)), Tsit5(); reltol = 1e-8, abstol = 1e-8)
run2(T) = solve(ODEProblem(sca, 1.0, (0.0, T)), Tsit5(); reltol = 1e-8, abstol = 1e-8)
core(T) = (i = init(ODEProblem(ode!, [1.0, 0.0], (0.0, T)), Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); solve!(i); i.u[1])
mk(T) = (init(ODEProblem(ode!, [1.0, 0.0], (0.0, T)), Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); 0.0)
function best(g, T); b = Inf; t0 = time(); while time() - t0 < 0.7; b = min(b, @elapsed Base.invokelatest(g, T)); end; return b; end
for (n, g) in (("in place", run1), ("scalar", run2), ("no saving", core), ("init alone", mk))
    a = @timed Base.invokelatest(g, 50.0); print(rpad(n, 12), "\tfirst ", round(1e3a.time), " ms, compiling ", round(1e3a.compile_time), "\tus at 50, 500, 5000:")
    for T in (50.0, 500.0, 5000.0); print("\t", round(1e6 * best(g, T); digits = 1)); end; println("\tsteps ", n in ("in place", "scalar") ? [length(g(T).t) for T in (50.0, 500.0, 5000.0)] : "")
end
