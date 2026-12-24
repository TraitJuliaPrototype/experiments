#-- 1 using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- 1 load
t = TraitCSV.read("visit1.csv")
#-- 2 describe
describe(t)
#-- 2 histogram
histogram(t; bins) = hist(floats(t, "conc"; skipmissing = true); bins, xlabel = "concentration (mg/L)")
#-- 2 save
save("hist.png", histogram(t; bins = 30))
#-- 3 a column of the type it must have
column(t, name, T) = (c = t[name]; c isa T ? c : throw(ArgumentError("the column $name holds other values than expected")))
#-- 3 the schema
columns(t) = (; group = column(t, "group", Vector{String}), hour = column(t, "hour", Vector{Int}),
                conc = column(t, "conc", Vector{Union{Missing, Float64}}))
#-- 3 the columns
d = columns(t);
#-- 3 the fit: a function
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(hour, conc)
    k = -cov(hour, log.(conc)) / var(hour)
    c0 = exp(mean(log.(conc)) + k * mean(hour))
    return (; c0, k)
end
#-- 3 the samples of a group
function samples(d, g)
    rows = (d.group .== g) .& .!ismissing.(d.conc)
    return d.hour[rows], Float64.(d.conc[rows])
end
#-- 3 the fits
fits = [fitdecay(samples(d, g)...) for g in unique(d.group)]
#-- 4 the right-hand side
function decay!(du, u, p, t)
    @. du = -p * u
    nothing
end
#-- 4 the simulation: a function
simulate(fits) = solve(ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits]), Tsit5())
#-- 4 solve
sol = simulate(fits)
#-- 5 the plot: a function
function fitplot(d, sol)
    fig = Figure()
    ax = Axis(fig[1, 1]; xlabel = "hours", ylabel = "concentration (mg/L)", title = "data and model")
    for (i, g) in enumerate(unique(d.group))
        scatter!(ax, samples(d, g)...)
        lines!(ax, sol.t, [u[i] for u in sol.u])
    end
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
save("hist.png", histogram(t; bins = 60))
#-- 7 one function of a path
function analyze(path)
    t = TraitCSV.read(path; types = (Int[], Union{Missing, Float64}[], String[]))
    d = columns(t)
    fits = [fitdecay(samples(d, g)...) for g in unique(d.group)]
    sol = simulate(fits)
    save("hist.png", histogram(t; bins = 60))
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
        if e isa ArgumentError
            println(stderr, "decay: ", e.msg::String)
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
