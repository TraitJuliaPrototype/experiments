#-- 1 using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- 1 load, to look
t = TraitCSV.read("visit1.csv")
#-- 1 the schema, printed
schema(t)
#-- 1 the schema, stated
struct Visit
    group::String
    hour::Int
    conc::Union{Missing, Float64}
end
#-- 1 load
t = TraitCSV.read("visit1.csv", Visit)
#-- 2 describe
describe(t)
#-- 2 rows without gaps
d = dropmissing(t, :conc)
#-- 2 histogram
histogram(d; bins) = hist(d.conc; bins, xlabel = "concentration (mg/L)")
#-- 2 save
save("hist.png", histogram(d; bins = 30))
#-- 3 the fit: a function
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(d)
    k = -cov(d.hour, log.(d.conc)) / var(d.hour)
    c0 = exp(mean(log.(d.conc)) + k * mean(d.hour))
    return (; c0, k)
end
#-- 3 the fits
fits = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
#-- 4 the right-hand side
function decay!(du, u, p, t)
    @. du = -p * u
    nothing
end
#-- 4 the simulation: a function
simulate(fits) = solve(ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits]), Tsit5(); saveat = 1.0)
#-- 4 solve
sol = simulate(fits);
#-- 4 the solution, by Julia's default
Base.show_default(stdout, sol)
