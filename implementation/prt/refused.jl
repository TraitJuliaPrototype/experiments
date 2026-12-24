# refused.jl <outdir>: a case the check refuses, given to the build with the library's own check left out: the build refuses it too (criterion 3)
using TraitWorld
out = abspath(ARGS[1]); mkpath(out)
file = joinpath(out, "ver.jl"); write(file, "main(args::Vector{String}) = (println(VersionNumber(length(args), 2)); 0)\n"); include(file)
println("the check: ", isfullytyped(fully_typed(main, (Vector{String},))))
kept = which(TraitWorld._check_before_build, (Any, Tuple))
Core.eval(TraitWorld, :(_check_before_build(@nospecialize(f), argtypes::Tuple; beside::Vector{Any} = Any[]) = (; by_name = Any[])))
println("the build: ", try Base.invokelatest(make_executable, main, joinpath(out, "ver")); "builds" catch e; first(sprint(showerror, e), 700) end)
