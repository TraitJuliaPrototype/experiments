# E-941: `program_report` of a demonstrator's program (`../w135/apps`), beside E-929's table.   program.jl <table|ode>
using TraitWorld
ENV["ODE_PLAIN"] = "0"; ENV["ODE_AD"] = "0"; ENV["TABLE_PLAIN"] = "0"
module App; using TraitWorld; end
include_string(App, replace(read(joinpath(ENV["B5R"], "experiments/implementation/w135/apps/$(ARGS[1]).jl"), String),
    "include(\"verify.jl\")" => "nothing", "include(\"jllhole.jl\")" => "", "(@main)" => "tmain"))
# (neither core is in a fully typed mode: asked as it is, no entry of the program is checked; then with the core named)
r0 = Base.invokelatest(program_report, App.tmain, (Vector{String},))
println("as it is: ", length(r0.entries), " entries of checked modules; without a check: ", r0.unchecked)
CORE = ARGS[1] == "ode" ? Base.invokelatest(() -> App.TraitDifferentialEquations.ODECore) : Base.invokelatest(() -> App.TraitTables.TableCore)
t = @elapsed r = Base.invokelatest(program_report, App.tmain, (Vector{String},); modules = Module[CORE])
show(stdout, MIME"text/plain"(), r); println("\npromised: ", promised(r), "; ", round(t; digits = 1), " s")
tab = Dict{Symbol,Int}(); for e in r.entries; tab[e.state] = get(tab, e.state, 0) + 1; end; println("states: ", tab)
bad = [e for e in r.entries if e.state === :fails]
println("program ", ARGS[1], ": errors ", length(r.check.refusals), ", entries ", length(r.entries), ", passed entries with an error ", length(bad))
