# odeproxy.jl (item 5): what each candidate rule would give at the start of a solve, written by hand in the source.
#   F: the methods that only pass the function on are compiled for its own type (`f::F where F`); Julia compiles them for `Function`
using OrdinaryDiffEqTsit5; const S = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore.SciMLBase; const OC = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore; const CC = Base.Compiler
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
prob() = ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0)); const P = prob(); mk() = (init(P, Tsit5(); reltol = 1e-8, abstol = 1e-8, save_everystep = false); nothing)
best(f) = (Base.invokelatest(f); b = Inf; t0 = time(); while time() - t0 < 1; b = min(b, @elapsed Base.invokelatest(f)); end; round(1e6b; digits = 2))
row(n) = println(rpad(n, 60), " us: ODEProblem ", best(prob), ", isinplace ", best(() -> S.isinplace(ode!, 4)), ", ODEFunction ", best(() -> ODEFunction{true, S.DEFAULT_SPECIALIZATION}(ode!)), ", init ", best(mk))
source(m) = (s = join(readlines(string(m.file))[m.line:end], "\n"); s[1:findfirst("\nend\n", s)[end]])
function redo(mod, m, subs...); s = source(m); for (a, b) in subs; count(a, s) >= 1 || error("not found: $a in $(first(s, 300))"); s = replace(s, a => b; count = 1); end; Core.eval(mod, Meta.parse(s)); end
row("as it is")
redo(S, which(S.isinplace, (Function, Int)), "f, inplace_param_number, fname = \"f\", iip_preferred = true;" => "f::F, inplace_param_number, fname = \"f\", iip_preferred = true;", "inplace_param_number - 1\n    )" => "inplace_param_number - 1\n    ) where {F}")
row("isinplace for F"); redo(S, which(S.numargs, (Function,)), "numargs(f)" => "numargs(f::F) where {F}"); row("  and numargs")
redo(S, which(ODEFunction{true, S.DEFAULT_SPECIALIZATION}, (Function,)), "        f;" => "        f::F;", "iip,\n" => "iip, F,\n"); row("  and ODEFunction")
redo(S, which(ODEProblem, (Function, Vector{Float64}, Tuple{Float64, Float64})), "ODEProblem(f, u0, tspan, p = NullParameters(); kwargs...)" => "ODEProblem(f::F, u0, tspan, p = NullParameters(); kwargs...) where {F}"); row("  and ODEProblem")
# T: calling a known type belongs to that type, whatever is known of one argument: the argument's test is made in place (here: asserted), and the integrator's type is known
redo(OC, which(OC._ode_init, (typeof(P), typeof(Tsit5()))), "        callback_cache,\n        kshortsize" => "        callback_cache::callback_cache_type,\n        kshortsize"); row("  and the integrator's constructor known at one open argument")
