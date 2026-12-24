# other.jl <directory>: a second program of the same packages, over the prepared image that the first one had written
const TW_ONLY = true
ENV["ARMS"] = "wait"; include("script.jl")
push!(inputs, """
function second(args::Vector{String})
    d = dropmissing(TraitCSV.read(args[1], Visit), :conc)
    for g in sort(unique(d.group))
        part = d[d.group .== g, :]
        println(g, ": ", length(part.hour), " rows, hours ", minimum(part.hour), " to ", maximum(part.hour))
    end
    return 0
end""")

include_string(Main, last(inputs), "REPL[1]")
second_ = Base.invokelatest(getglobal, Main, :second)
out = joinpath(ARGS[1], "second")
for i in 1:2
    println("build: ", round(@elapsed(Base.invokelatest(make_executable, second_, out; quick = true, session = inputs)); digits = 2), " s")
end
script = read(out, String); traced = joinpath(ARGS[1], "second-traced"); trace = joinpath(ARGS[1], "second.trace")
write(traced, replace(script, "--startup-file=no" => "--startup-file=no --trace-compile=$trace")); chmod(traced, 0o755); rm(trace; force = true)
run(`$traced $(joinpath(ARGS[1], "visit2.csv"))`)
println("compiled in the run: ", isfile(trace) ? read(trace, String) : "nothing")
