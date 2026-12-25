#-- 1 using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- 1 load, to look
t = TraitCSV.read("visit1.csv")
#-- 1 the schema, printed
schema(t)
#-- 1 the schema, made from the table
@schema Visit t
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
sol = simulate(fits)
#-- 5 the plot: a function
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
#-- 5 data and solution
save("fit.png", fitplot(d, sol))
#-- 6 another right-hand side
function decay!(du, u, p, t)
    @. du = -p * u / (1 + u / 20)      # saturates at high concentrations
    nothing
end
#-- 6 solve again
sol = simulate(fits)
#-- 6 plot again
save("fit.png", fitplot(d, sol))
#-- 6 more bins
save("hist.png", histogram(d; bins = 60))
#-- 7 one function of a path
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
#-- 7 it runs
analyze("visit1.csv")
#-- 7 a main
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
#-- 7 the sample file goes
mv("visit1.csv", "sample/visit1.csv")
#-- 7 a quick binary
make_executable(main, "quick"; quick = true)
#-- 7 the trimmed binary
make_executable(main, "small")
#-- 8 the second file, the quick binary
run(`./quick visit2.csv`)
#-- 8 the second file, the trimmed binary
run(`./small visit2.csv`)
#-- 8 the second file, the session
cd(() -> analyze("../visit2.csv"), "s")
#-- 8 the schema again, with a field stated
@schema Visit t hour::Union{Missing, Int}
#-- 9 the image of checks loaded
println("CHECKS ", TraitWorld._LIST_LOADED[] === nothing ? "none" : TraitWorld._LIST_LOADED[][[1, 3]], " left ", length(TraitWorld._LEFT))
