# (e) an ODE solved as the tutorial writes it
using OrdinaryDiffEq
#--- work
lv!(du, u, p, t) = (du[1] = p[1] * u[1] - p[2] * u[1] * u[2]; du[2] = -p[3] * u[2] + p[4] * u[1] * u[2]; nothing)
prob = ODEProblem(lv!, [1.0, 1.0], (0.0, 10.0), [1.5, 1.0, 3.0, 1.0])
sol = solve(prob)
println(sol.retcode, " ", sol(5.0), " ", sol.u[end])
sol2 = solve(prob, Tsit5(); saveat = 0.5, reltol = 1e-8)
println(length(sol2.t))
sol3 = solve(prob, Rodas5P())
println(sol3.retcode)
f(u, p, t) = 1.01u
println(solve(ODEProblem(f, 0.5, (0.0, 1.0))).u[end])
