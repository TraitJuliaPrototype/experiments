#-- 1 using
using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5, Statistics
#-- 1 load
t = CSV.read("visit1.csv", DataFrame)
#-- 2 describe
describe(t)
#-- 2 histogram
histogram(t; bins) = hist(collect(skipmissing(t.conc)); bins, axis = (; xlabel = "concentration (mg/L)"))
#-- 2 save
save("hist.png", histogram(t; bins = 30))
#-- 3 the fit: a function
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(hour, conc)
    k = -cov(hour, log.(conc)) / var(hour)
    c0 = exp(mean(log.(conc)) + k * mean(hour))
    return (; c0, k)
end
#-- 3 the fits
fits = combine(groupby(dropmissing(t), :group), [:hour, :conc] => fitdecay => AsTable)
#-- 4 the right-hand side
function decay!(du, u, p, t)
    @. du = -p * u
end
#-- 4 the simulation: a function
simulate(fits) = solve(ODEProblem(decay!, fits.c0, (0.0, 24.0), fits.k), Tsit5())
#-- 4 solve
sol = simulate(fits)
#-- 5 the plot: a function
function fitplot(t, sol)
    fig = Figure()
    ax = Axis(fig[1, 1]; xlabel = "hours", ylabel = "concentration (mg/L)", title = "data and model")
    for (i, g) in enumerate(groupby(dropmissing(t), :group))
        scatter!(ax, g.hour, g.conc; label = g.group[1])
        lines!(ax, sol.t, sol[i, :])
    end
    axislegend(ax)
    return fig
end
#-- 5 data and solution
save("fit.png", fitplot(t, sol))
#-- 6 another right-hand side
function decay!(du, u, p, t)
    @. du = -p * u / (1 + u / 20)      # saturates at high concentrations
end
#-- 6 solve again
sol = simulate(fits)
#-- 6 plot again
save("fit.png", fitplot(t, sol))
#-- 6 more bins
save("hist.png", histogram(t; bins = 60))
#-- 7 one function of a path
function analyze(path)
    t = CSV.read(path, DataFrame)
    fits = combine(groupby(dropmissing(t), :group), [:hour, :conc] => fitdecay => AsTable)
    sol = simulate(fits)
    save("hist.png", histogram(t; bins = 60))
    save("fit.png", fitplot(t, sol))
    for (f, c) in zip(eachrow(fits), sol.u[end])
        println(f.group, ": c0 = ", round(f.c0; digits = 3), ", k = ", round(f.k; digits = 4), ", after a day ", round(c; digits = 3))
    end
end
#-- 7 it runs
analyze("visit1.csv")
#-- 8 the second file, the session
analyze("visit2.csv")
