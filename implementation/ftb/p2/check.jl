# check.jl <prog.jl> : the program run in a session, its program_report with the bounds engine on
using TraitWorld
println("engine compiled in: ", isdefined(TraitWorld, :Bounds))
t = @elapsed include(ARGS[1]); println("loaded in ", round(t; digits = 1), " s")
Base.invokelatest(main, String[])
t = @elapsed r = Base.invokelatest(program_report, main, (Vector{String},))
show(stdout, MIME"text/plain"(), r); println("\npromised: ", promised(r), "; ", round(t; digits = 1), " s")
