# where the 40 s of `make_executable` go: the check in the session, then the build's own process. The program: ablate.py's `final`
using TraitWorld
include(joinpath(ENV["P"], "final-defs.jl"))
a = time(); r = fully_typed(main, (Vector{String},)); println("the check in the session, first: ", round(time() - a; digits = 1), " s, ok: ", isfullytyped(r))
a = time(); r = fully_typed(main, (Vector{String},)); println("the check, again: ", round(time() - a; digits = 2), " s")
a = time(); make_executable(main, joinpath(ENV["P"], "decay-split")); println("make_executable after it: ", round(time() - a; digits = 1), " s")
exit(0)
