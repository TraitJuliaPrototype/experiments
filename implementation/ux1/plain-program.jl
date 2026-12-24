# the plain session's definitions as a program: what plain Julia's --trim says to it (plain-trim.sh)
using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5, Statistics
histogram(t; bins) = hist(collect(skipmissing(t.conc)); bins, axis = (; xlabel = "concentration (mg/L)"))
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(hour, conc)
    k = -cov(hour, log.(conc)) / var(hour)
    c0 = exp(mean(log.(conc)) + k * mean(hour))
    return (; c0, k)
end
simulate(fits) = solve(ODEProblem(decay!, fits.c0, (0.0, 24.0), fits.k), Tsit5())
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
function decay!(du, u, p, t)
    @. du = -p * u / (1 + u / 20)      # saturates at high concentrations
end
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
function (@main)(args::Vector{String})
    analyze(args[1])
    return 0
end
