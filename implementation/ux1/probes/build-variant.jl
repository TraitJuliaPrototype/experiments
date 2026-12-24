# build-variant.jl: a variant of ablate.py (ENV V) built and run on ENV F's files
using TraitWorld
include(joinpath(ENV["P"], ENV["V"] * "-defs.jl")); b = joinpath(ENV["P"], "decay-variant")
make_executable(main, b)
for f in split(ENV["F"]); println("--- ", f); flush(stdout); run(ignorestatus(pipeline(`$b $f`; stdout, stderr = stdout))); end
exit(0)
