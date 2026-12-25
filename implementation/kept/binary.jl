# binary.jl <directory>: a session whose first question is a quick binary of the target program (E-972's session, E-978's build), then its run
const inputs = String[]
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
for p in split(read(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 the binary") && break
    push!(inputs, body); startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
out = joinpath(mkpath(ARGS[1]), "decay")
t = time_ns(); redirect_stdout(() -> Base.invokelatest(make_executable, Base.invokelatest(getglobal, Main, :main), out; quick = true, session = inputs), devnull)
println("a quick binary: ", round(Int, (time_ns() - t) / 1e6), " ms; its run ", success(`$out visit2.csv`) ? "succeeds" : "FAILS")
# the prepared image and what the check left are written in the background: this session waits for the first
for p in values(TraitWorld._PREPARING); wait(p); end
