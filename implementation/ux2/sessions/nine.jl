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
    conc::Option{Float64}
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
#-- 7 the binary
make_executable(main, "decay")
#-- 8 the second file, the binary
run(`./decay visit2.csv`)
#-- 8 the second file, the session
analyze("visit2.csv")
#-- 8 a file with no missing cell
run(ignorestatus(`./decay full.csv`))
#-- 8 the wrong schema
run(ignorestatus(`./decay wrong.csv`))
#-- 8 the wrong type
run(ignorestatus(`./decay wrongtype.csv`))
#-- 8 no file
run(ignorestatus(`./decay none.csv`))
#-- 9 the draws: a function
# each draw: the fit moved by up to 10 %, a sequence that is the same in every run
function band(prob, fits, draws)
    ends = zeros(draws)
    for i in 1:draws
        s = 1 + 0.2 * (mod(i * 0.6180339887, 1.0) - 0.5)
        sol = solve(prob([f.c0 * s for f in fits], [f.k / s for f in fits]), Tsit5(); saveat = 24.0)
        ends[i] = sol.u[end][1]
    end
    return mean(ends), std(ends)
end
#-- 9 the analysis with its uncertainty
function analyze(prob, path, draws)
    d = dropmissing(TraitCSV.read(path, Visit), :conc)
    fits = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
    band(prob, fits, 10)
    t = time_ns(); m, s = band(prob, fits, draws); ms = (time_ns() - t) / 1e6
    println("after a day ", round(m; digits = 4), " +- ", round(s; digits = 4))
    println(stderr, "the draws: ", round(ms; digits = 1), " ms")
    return 0
end
#-- 9 a main
problem(u0, k) = ODEProblem(decay!, u0, (0.0, 24.0), k)
#-- 9 a main 2
main1(args::Vector{String}) = analyze(problem, args[1], parse(Int, args[2]))
#-- 9 run
main1(["visit1.csv", "5000"])
#-- 9 run again
main1(["visit1.csv", "5000"])
#-- 9 compiled_for
problem2(u0, k) = ODEProblem(compiled_for(decay!), u0, (0.0, 24.0), k)
#-- 9 compiled_for: a main
main2(args::Vector{String}) = analyze(problem2, args[1], parse(Int, args[2]))
#-- 9 compiled_for: run
main2(["visit1.csv", "5000"])
#-- 9 compiled_for: run again
main2(["visit1.csv", "5000"])
#-- 9 the quick binary
make_executable(main1, "quick"; quick = true)
#-- 9 the small binary
make_executable(main1, "small")
#-- 9 the small binary with compiled_for
make_executable(main2, "small-fast")
