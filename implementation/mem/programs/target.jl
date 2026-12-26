# the target session's program (../../sch/sessions/target.jl): what its last build holds
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
struct Visit
    group::String
    hour::Int
    conc::Union{Missing, Float64}
end
histogram(d; bins) = hist(d.conc; bins, xlabel = "concentration (mg/L)")
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(d)
    k = -cov(d.hour, log.(d.conc)) / var(d.hour)
    c0 = exp(mean(log.(d.conc)) + k * mean(d.hour))
    return (; c0, k)
end
function decay!(du, u, p, t)
    @. du = -p * u / (1 + u / 20)      # saturates at high concentrations
    nothing
end
simulate(fits) = solve(ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits]), Tsit5(); saveat = 1.0)
function fitplot(d, sol)
    fig = Figure()
    ax = Axis(fig[1, 1]; xlabel = "hours", ylabel = "concentration (mg/L)", title = "data and model")
    for (i, g) in enumerate(unique(d.group))
        s = d[d.group .== g, :]
        scatter!(ax, s.hour, s.conc; label = g)
        lines!(ax, sol.t, sol[i, :])
    end
    axislegend(ax)
    return fig
end
function analyze(path)
    d = dropmissing(TraitCSV.read(path, Visit), :conc)
    fits = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
    sol = simulate(fits)
    save("hist.png", histogram(d; bins = 60))
    save("fit.png", fitplot(d, sol))
    for (g, f, c) in zip(unique(d.group), fits, sol.u[end])
        println(g, ": c0 = ", round(f.c0; digits = 3), ", k = ", round(f.k; digits = 4), ", after a day ", round(c; digits = 3))
    end
end
function main(args::Vector{String})
    try
        analyze(args[1])
        return 0
    catch e
        if e isa CSVError
            println(stderr, "decay: ", sprint(showerror, e))
        elseif e isa SystemError
            println(stderr, "decay: ", e.prefix, ": ", Libc.strerror(e.errnum))
        else
            rethrow()
        end
        return 1
    end
end
