# the originals' tests of each piece, run on the module(s) loaded in Main under the original's name
using Test
function run_tests(piece)
    if piece == "containers"
        include(OC)
        Core.eval(Main, :(using .OrderedCollections: OrderedDict; using .DataStructures))
        include(joinpath(DS, "test/test_accumulator.jl")); include(joinpath(DS, "test/test_binheap.jl"))
    elseif piece == "toml"
        include(joinpath(@__DIR__, "toml/runtests.jl"))
    else
        include(joinpath(@__DIR__, "stats/runtests.jl"))
    end
end
