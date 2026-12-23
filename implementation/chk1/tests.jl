# chk1: the originals' tests of the three ports (../arch2/testenv.jl), through their plain layers, on the first round's sources.   SETTING=off one.sh tests.jl <label> <piece> [sources]
using TraitWorld
include("../arch2/paths.jl"); include("../arch2/testenv.jl")
piece = ARGS[1]; D = joinpath(@__DIR__, get(ARGS, 2, "first"), piece)
Base.with_logger(() -> (include("../arch2/tier.jl"); include(joinpath(D, "trait.jl")); include(joinpath(D, "plain.jl"))), Base.CoreLogging.NullLogger())
piece == "toml" && @eval Main const PRINTER = TOMLPrinter
try Base.invokelatest(run_tests, piece) catch e; println("TESTS\t", first(sprint(showerror, e), 300)); end
