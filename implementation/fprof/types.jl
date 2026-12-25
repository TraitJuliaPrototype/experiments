# types.jl (finding 1038): the callback set of a solve's integrator, on the first solve of a session and later, without and with tolerances.
using OrdinaryDiffEqTsit5
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing); prob() = ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0))
cb(i) = string(typeof(i.opts.callback), "  cache ", typeof(i).parameters[16])
a = @timed i = Base.invokelatest(() -> init(prob(), Tsit5())); println("init, no options:      ", cb(i), "  ", round(1e3a.time), " ms")
a = @timed i = Base.invokelatest(() -> init(prob(), Tsit5(); reltol = 1e-8, abstol = 1e-8)); println("init, tolerances:      ", cb(i), "  ", round(1e3a.time), " ms")
a = @timed s = Base.invokelatest(() -> solve(prob(), Tsit5())); println("solve, no options:     ", round(1e3a.time), " ms, problem's keywords ", typeof(s.prob.kwargs))
a = @timed s = Base.invokelatest(() -> solve(prob(), Tsit5(); reltol = 1e-8, abstol = 1e-8)); println("solve, tolerances:     ", round(1e3a.time), " ms")
D = parentmodule(typeof(OrdinaryDiffEqTsit5.OrdinaryDiffEqCore.DiffEqBase.solve_call)) ; B = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore.DiffEqBase
p = Base.invokelatest(B.get_concrete_problem, prob(), true); println("concrete problem:      ", typeof(p.kwargs))
k = Base.invokelatest(() -> B.merge_problem_kwargs(p; reltol = 1e-8, abstol = 1e-8)); println("merged keywords:       ", typeof(k))
