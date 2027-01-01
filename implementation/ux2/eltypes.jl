# what finding 1200 changes for values a user of this session can make: the element type of vectors, on the build and on its base
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const text = read(joinpath(ARGS[1], "..", "sch", "sessions", "target.jl"), String)
for p in split(text, r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 one function") && break
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
g!(du, u, p, t) = (du[1] = -u[1]; nothing)
exprs = ["d.group", "d.hour", "d.conc", "t.conc", "fits", "sol.t", "sol.u", "unique(d.group)",
    "[sol, sol]", "[fitplot(d, sol), fitplot(d, sol)]", "[d, t]", "[d.conc, t.conc]", "[d.conc, d.hour]", "[t.group, unique(d.group)]",
    "[d.hour, [1, 2]]", "[d.conc, [1.0, 2.0]]", "[sol[1, :], sol.t]", "[sol.t, d.hour]",
    "vcat(d.hour, [1, 2])", "vcat(d.conc, [1.0])", "vcat(d.conc, t.conc)", "vcat(t.group, [\"x\"])", "vcat(sol[1, :], sol[2, :])",
    "vcat(d.hour, sol.t)", "vcat(d, t)", "[t.conc[1], 1.0]", "[t.conc[1], missing]", "map(g -> d[d.group .== g, :], unique(d.group))",
    "map(g -> d[d.group .== g, :].conc, unique(d.group))", "map(i -> sol[i, :], 1:3)", "[decay!, g!]", "[compiled_for(decay!), decay!]",
    "[ODEProblem(decay!, [1.0], (0.0, 1.0), [1.0]), ODEProblem(g!, [1.0], (0.0, 1.0))]", "[Tsit5(), Tsit5()]",
    "[scatter([1.0], [1.0]), lines([1.0], [1.0])]", "[describe(t), describe(d)]", "merge((; a = d.conc), (; b = d.hour))", "union(d.hour, [30])"]
for s in exprs
    r = try
        v = redirect_stdout(() -> include_string(Main, s, "REPL[2]"), devnull)
        v isa AbstractArray ? string(nameof(typeof(v)), " eltype ", eltype(v)) : string(typeof(v))
    catch e
        "ERROR " * first(sprint(showerror, e), 150)
    end
    println(s, "\t", length(r) > 220 ? first(r, 220) * "…" : r)
end
