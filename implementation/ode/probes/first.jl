# first.jl: the first problem and its first solve in a fresh process, as time.jl's (README, "The first solve"). With `--trace-compile` the time is split by method.
using TraitDifferentialEquations
lorenz!(du, u, p, t) = (du[1] = p[1] * (u[2] - u[1]); du[2] = u[1] * (p[2] - u[3]) - u[2]; du[3] = u[1] * u[2] - p[3] * u[3]; nothing)
const P0 = [10.0, 28.0, 8 / 3]; const U0 = [1.0, 0.0, 0.0]
const T1 = time_ns(); println(stderr, "BEGIN")
const PL = ODEProblem(lorenz!, U0, (0.0, 100.0), P0)
const T2 = time_ns(); println(stderr, "MADE")
solve(PL, Tsit5())
const T3 = time_ns(); println(stderr, "SOLVED")
println("F ", (T2 - T1) / 1e6, " ", (T3 - T2) / 1e6)
