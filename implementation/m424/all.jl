# m424: every case of a table in one process (the gate n181).      all.jl cases | all.jl pattern <case ...>
include(ARGS[1] == "cases" ? "probe.jl" : "pattern.jl")
ARGS[1] == "cases" ? foreach(c -> (probe(c, "plain"); probe(c, "try")), sort!(collect(keys(CASES)))) : foreach(pattern, ARGS[2:end])
