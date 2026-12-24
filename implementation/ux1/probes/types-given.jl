# the reader told its candidate types: does the binary then take a file whose column happens to have no missing cell?
using TraitWorld
include(joinpath(ENV["P"], ENV["V"] * "-defs.jl"))
make_executable(main, joinpath(ENV["P"], "decay-types"))
for f in ("visit2.csv", "full.csv", "wrongtype.csv"); println("--- ", f); run(ignorestatus(`$(joinpath(ENV["P"], "decay-types")) $f`)); end
exit(0)
