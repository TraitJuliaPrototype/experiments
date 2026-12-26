# upstream's ODE solver (OrdinaryDiffEqTsit5) at a typed right-hand side: the line of finding 1038 as it is, and the package's own repair, one `::Bool`; then `init` (1046)
using OrdinaryDiffEqTsit5
const OC = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore
best(g) = (Base.invokelatest(g); b = Inf; t0 = time(); while time() - t0 < 1.5; b = min(b, @elapsed Base.invokelatest(g)); end; 1e3b)
row(n, g) = println("ROW\t", rpad(n, 44), "\t", round(best(g); digits = 4), "\tms")
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing); sca(u, p, t) = -0.5 * u * cos(t)
long() = solve(ODEProblem(sca, 1.0, (0.0, 5000.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8).u[end]
short() = solve(ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8).u[end][1]
const PR = ODEProblem(sca, 1.0, (0.0, 5.0)); inits() = (for _ in 1:1000; init(PR, Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); end; nothing)
row("scalar, 30,243 steps", long); row("in place, 84 steps", short); row("1000 init", inits)
m = only(methods(OC.handle_callbacks!)); src = join(readlines(string(m.file))[m.line:end], "\n"); src = src[1:findfirst("\nend\n", src)[end]]
a = "integrator.derivative_discontinuity = continuous_modified | discrete_modified"; @assert count(a, src) == 1
Core.eval(OC, Meta.parse(replace(src, a => "integrator.derivative_discontinuity = (continuous_modified | discrete_modified)::Bool")))
row("scalar, with ::Bool", long); row("in place, with ::Bool", short)
# 1046: the integrator's constructor is called with one argument of no known type; its owner declares it owner-only (the stage's julia alone;
# another right-hand side, whose `init` is compiled after the declaration)
sca2(u, p, t) = -0.5 * u * cos(t)
const PR2 = ODEProblem(sca2, 1.0, (0.0, 5.0)); inits2() = (for _ in 1:1000; init(PR2, Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); end; nothing)
import Libdl
has = Libdl.dlsym(Libdl.dlopen("libjulia-internal"), :jl_set_owner_arguments; throw_error = false) !== nothing
has && ccall(:jl_set_owner_arguments, Cvoid, (Any, Any, UInt8), OC, :ODEIntegrator, 0x00)
row("1000 init, constructor owner-only (own)", inits2)
println("RESULT of init\t", Base.infer_return_type(init, Tuple{typeof(PR2), typeof(Tsit5())}) |> t -> first(string(t), 80))
