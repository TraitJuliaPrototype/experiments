# FT-1b: the same program, whose driver asks for it to be fully typed (as `make_executable`'s does)
include(joinpath(@__DIR__, "plain.jl"))
Base.Compiler.trim_program!(Main)
