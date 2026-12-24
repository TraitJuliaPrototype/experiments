#-- 1 using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- 1 load
t = TraitCSV.read("visit1.csv")
#-- 2 describe
describe(t)
#-- 2 histogram
f = hist(floats(t, "conc"; skipmissing = true); bins = 30, xlabel = "concentration (mg/L)", title = "all samples")
#-- 2 save
save("hist.png", f)
#-- 3 the fit: a function
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(hour, conc)
    k = -cov(hour, log.(conc)) / var(hour)
    c0 = exp(mean(log.(conc)) + k * mean(hour))
    return (; c0, k)
end
#-- 3 the groups
groups = unique(t["group"])
#-- 3 the fits
fits = map(groups) do g
    rows = (t["group"] .== g) .& .!ismissing.(t["conc"])
    fitdecay(t["hour"][rows], t["conc"][rows])
end
#-- 4 the right-hand side
function decay!(du, u, p, t)
    @. du = -p * u
    nothing
end
#-- 4 the problem
prob = ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits])
#-- 4 solve
sol = solve(prob, Tsit5())
#-- 5 data and solution
begin
    fig = Figure()
    ax = Axis(fig[1, 1]; xlabel = "hours", ylabel = "concentration (mg/L)", title = "data and model")
    for (i, g) in enumerate(groups)
        rows = (t["group"] .== g) .& .!ismissing.(t["conc"])
        scatter!(ax, t["hour"][rows], t["conc"][rows])
        lines!(ax, sol.t, [u[i] for u in sol.u])
    end
    save("fit.png", fig)
end
#-- 6 another right-hand side
function decay!(du, u, p, t)
    @. du = -p * u / (1 + u / 20)      # saturates at high concentrations
    nothing
end
#-- 6 solve again
sol = solve(prob, Tsit5())
#-- 6 more bins
save("hist.png", hist(floats(t, "conc"; skipmissing = true); bins = 60, xlabel = "concentration (mg/L)", title = "all samples"))
#-- 7 a group's fit
function fitgroup(group, hour, conc, g)
    rows = (group .== g) .& .!ismissing.(conc)
    return fitdecay(hour[rows], Float64.(conc[rows]))
end
#-- 7 one function of a path
function analyze(path)
    t = TraitCSV.read(path)
    group = t["group"]::Vector{String}
    hour = t["hour"]::Vector{Int}
    conc = t["conc"]::Vector{Union{Missing, Float64}}
    save("hist.png", hist(collect(skipmissing(conc)); bins = 60, xlabel = "concentration (mg/L)", title = path))
    groups = unique(group)
    fits = [fitgroup(group, hour, conc, g) for g in groups]
    prob = ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits])
    sol = solve(prob, Tsit5())
    fig = Figure()
    ax = Axis(fig[1, 1]; xlabel = "hours", ylabel = "concentration (mg/L)", title = path)
    for (i, g) in enumerate(groups)
        rows = (group .== g) .& .!ismissing.(conc)
        scatter!(ax, hour[rows], conc[rows])
        lines!(ax, sol.t, [u[i] for u in sol.u])
    end
    save("fit.png", fig)
    for (g, f, c) in zip(groups, fits, sol.u[end])
        println(g, ": c0 = ", round(f.c0; digits = 3), ", k = ", round(f.k; digits = 4), ", after a day ", round(c; digits = 3))
    end
end
#-- 7 it runs
analyze("visit1.csv")
#-- 7b the errors by their types
function main(args::Vector{String})
    try
        analyze(args[1])
        return 0
    catch e
        if e isa ArgumentError
            println(stderr, "decay: ", e.msg::String)
        elseif e isa SystemError
            println(stderr, "decay: ", e.prefix, ": ", Libc.strerror(e.errnum))
        elseif e isa TypeError
            println(stderr, "decay: a column of another type: expected ", e.expected)
        else
            rethrow()
        end
        return 1
    end
end
#-- 7b the binary
make_executable(main, "decay-b")
#-- 7b the wrong schema
run(ignorestatus(`./decay-b wrong.csv`))
#-- 7b the wrong type
run(ignorestatus(`./decay-b wrongtype.csv`))
#-- 7b no file
run(ignorestatus(`./decay-b none.csv`))
#-- 7h the check asked for by the user, once per column
function column(t, name, T)
    c = t[name]
    c isa T || (println(stderr, "decay: the column ", name, " holds other values than expected"); exit(2))
    return c
end
#-- 7h a main
main(args::Vector{String}) = (t = TraitCSV.read(args[1]); println(sum(column(t, "hour", Vector{Int}))); 0)
#-- 7h the binary
make_executable(main, "decay-h")
#-- 7h the wrong type
run(ignorestatus(`./decay-h wrongtype.csv`))
#-- 7h right
run(ignorestatus(`./decay-h visit2.csv`))
