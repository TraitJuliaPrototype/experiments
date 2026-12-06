# project: TraitWorld
# E-564 (b): a load compiles (almost) nothing. The trait forks' `using CSV, DataFrames` (forks/env_forks, product
# setting, one thread) traced with --trace-compile: the library's work at a load (the membership's records, the
# check instances) is in its image and compiled once, whatever the members and operations. A generic call at a value
# typed per function or per member (a tuple holding a function in a `Set`: 20 compiles, 0.45 s on the head before its
# fix) shows here as one compile per operation. The bound: at most 4 lines (the head's after the fix: 2, Base's
# `length` at a vector of pairs and `_methods_by_ftype`), none of them at a trait package's function.
R = normpath(joinpath(@__DIR__, "..", "..", ".."))
proj = joinpath(R, "forks", "env_forks")
jl = Base.julia_cmd()
withenv("JULIA_NUM_THREADS" => "1", "JULIA_PKG_OFFLINE" => "true") do
    run(`$jl --startup-file=no --project=$proj -e "using CSV, DataFrames"`)    # the images, written first
    trace = tempname()
    run(`$jl --startup-file=no --project=$proj --trace-compile=$trace -e "using CSV, DataFrames, Statistics, Dates"`)
    lines = filter(l -> startswith(l, "precompile"), readlines(trace))
    bad = filter(l -> occursin(r"ColumnCore|ColumnParsers|TraitWorld|Set\{Tuple\{Any", l), lines)
    @assert isempty(bad) "a load compiles at a trait package's function:\n" * join(bad, "\n")
    @assert length(lines) <= 4 "a load compiles $(length(lines)) instances:\n" * join(lines, "\n")
    println("n75_load_compiles: OK ($(length(lines)) compiles at the load)")
end
