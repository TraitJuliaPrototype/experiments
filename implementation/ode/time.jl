# The solver's hot cases, engine off (time.sh). One process: the load, the first solve, then each case's least and median time and its allocations.
const T0 = time_ns()
using TraitDifferentialEquations, TraitWorld
const LOAD = (time_ns() - T0) / 1e6
const ForwardDiff = TraitDifferentialEquations.ForwardDiff
lorenz!(du, u, p, t) = (du[1] = p[1] * (u[2] - u[1]); du[2] = u[1] * (p[2] - u[3]) - u[2]; du[3] = u[1] * u[2] - p[3] * u[3]; nothing)
const P0 = [10.0, 28.0, 8 / 3]; const U0 = [1.0, 0.0, 0.0]
const T1 = time_ns()
const PL = ODEProblem(lorenz!, U0, (0.0, 100.0), P0)
solve(PL, Tsit5())
const FIRST = (time_ns() - T1) / 1e6
struct Lorenz3; u0::Vector{Float64}; tspan::Tuple{Float64,Float64}; p::Vector{Float64}; end
TraitDifferentialEquations.rhs!(m::Lorenz3, du::Vector{Float64}, u::Vector{Float64}, t::Float64) =
    (du[1] = m.p[1] * (u[2] - u[1]); du[2] = u[1] * (m.p[2] - u[3]) - u[2]; du[3] = u[1] * u[2] - m.p[3] * u[3]; nothing)
@implement ODEProblemTrait Lorenz3
const PT = Lorenz3(U0, (0.0, 100.0), P0)
function chain!(du, u, p, t)
    n = length(u); k = p[1]
    @inbounds for i in 1:n
        l = i == 1 ? 0.0 : u[i-1]; r = i == n ? 0.0 : u[i+1]
        du[i] = k * (l - 2 * u[i] + r)
    end
    nothing
end
const PC = ODEProblem(chain!, [sin(0.01 * i) for i in 1:1000], (0.0, 100.0), [1.0])
rober!(du, u, p, t) = (du[1] = -p[1] * u[1] + p[3] * u[2] * u[3]; du[2] = p[1] * u[1] - p[2] * u[2]^2 - p[3] * u[2] * u[3]; du[3] = p[2] * u[2]^2; nothing)
const PR = ODEProblem(rober!, [1.0, 0.0, 0.0], (0.0, 1e5), [0.04, 3e7, 1e4])
loss(p) = (s = solve(ODEProblem(lorenz!, eltype(p).(U0), (0.0, 10.0), p), Tsit5(); saveat = 1.0); sum(sum(abs2, u) for u in s.u))
const KICK = DiscreteCallback((u, t, i) -> t > 50.0 && t < 50.1, i -> (i.u[1] += 1.0; nothing))
const EVENT = ContinuousCallback((u, t, i) -> u[1], i -> nothing)
const CASES = ["lorenz function" => () -> solve(PL, Tsit5()), "lorenz problem type" => () -> solve(PT, Tsit5()), "chain 1000" => () -> solve(PC, Tsit5()),
               "robertson rodas5" => () -> solve(PR, Rodas5()), "gradient" => () -> ForwardDiff.gradient(loss, P0),
               "lorenz callbacks" => () -> solve(PL, Tsit5(); callback = (KICK, EVENT))]
function measure(f)
    f(); f(); ts = Float64[]; t0 = time()
    while (time() - t0 < 1.5 || length(ts) < 15) && length(ts) < 2000
        t = time_ns(); f(); push!(ts, (time_ns() - t) / 1e3)
    end
    sort!(ts); f(); a = @allocated(f())
    return ts[1], ts[(end + 1) ÷ 2], a, length(ts)
end
println("T load ", LOAD); println("T first ", FIRST)
for (n, f) in CASES
    a, b, c, k = Base.invokelatest(measure, f)
    println("C ", replace(n, ' ' => '_'), " ", a, " ", b, " ", c, " ", k)
end
