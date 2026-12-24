# fast.jl <directory>: the last step of the one session, the user's idea of 2026-12-24: after the quick binary, `compiled_for` and
# the full build for a small and fast one. The heavier simulation: the uncertainty of the fit, `draws` parameter pairs around it, each solved.
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const inputs = String[]
for p in split(read(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 one function") && break
    push!(inputs, body); startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
common = """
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
function analyze(prob, path, draws)
    d = dropmissing(TraitCSV.read(path, Visit), :conc)
    fits = [fitdecay(d[d.group .== g, :]) for g in unique(d.group)]
    band(prob, fits, 10)
    t = time_ns(); m, s = band(prob, fits, draws); ms = (time_ns() - t) / 1e6
    println("after a day ", round(m; digits = 4), " +- ", round(s; digits = 4))
    println(stderr, "the draws: ", round(ms; digits = 1), " ms")
    return 0
end
"""
progs = ["plain" => "problem(u0, k) = ODEProblem(decay!, u0, (0.0, 24.0), k)\nmain1(args::Vector{String}) = analyze(problem, args[1], parse(Int, args[2]))\n",
         "fast" => "problem2(u0, k) = ODEProblem(compiled_for(decay!), u0, (0.0, 24.0), k)\nmain2(args::Vector{String}) = analyze(problem2, args[1], parse(Int, args[2]))\n"]
for b in (common, last.(progs)...)
    push!(inputs, b); include_string(Main, b, "REPL[1]")
end
# in the session, twice each: the first compiles
for _ in 1:2, m in (:main1, :main2)
    t = time_ns(); Base.invokelatest(getglobal(Main, m), ["visit1.csv", "5000"]); println("session ", m, " ", round((time_ns() - t) / 1e9; digits = 2), " s"); flush(stdout)
end
for (m, name, kw) in ((:main1, "quick", (; quick = true)), (:main1, "small", (;)), (:main2, "small-fast", (;)))
    t = time_ns()
    try
        Base.invokelatest(make_executable, getglobal(Main, m), joinpath(ARGS[1], name); session = inputs, kw...)
        println("built ", name, " in ", round((time_ns() - t) / 1e9; digits = 1), " s")
    catch e
        println("NOT BUILT ", name); showerror(stdout, e); println()
    end
    flush(stdout)
end
