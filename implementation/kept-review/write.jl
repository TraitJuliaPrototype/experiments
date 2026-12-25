# write.jl <directory> <seed>...: programs of rounds.jl as files
include(joinpath(@__DIR__, "rounds.jl"))
for s in ARGS[2:end]
    open(io -> foreach(x -> println(io, Base.remove_linenums!(x)), program(parse(Int, s))), joinpath(ARGS[1], "r$s.jl"), "w")
end
