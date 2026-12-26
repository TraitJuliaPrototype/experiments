# juliac's driver with the trial (../trial.jl) in the compiler; MEM_TREE: the julia tree (../env.sh)
include(joinpath(@__DIR__, "..", "trial.jl"))
include(joinpath(ENV["MEM_TREE"], "test", "trimming", "juliac-buildscript.jl"))
