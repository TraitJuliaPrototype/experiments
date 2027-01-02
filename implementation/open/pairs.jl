# the pairs of methods that tie in a module's package (`tie_faults`), and the time the question takes, at its second call:   pairs.sh
using TraitWorld
if ARGS[1] == "port"; @eval using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations; end
mod(N) = ARGS[1] != "port" ? Base.require(Main, N) : N === :TableCore ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
for N in Symbol.(split(ARGS[2], ","))
    M = mod(N); ask() = Base.invokelatest(TraitWorld.Bounds.tie_faults, M); ask()
    t = minimum(@elapsed(ask()) for _ in 1:3); fs = ask()
    println("TIES ", N, " ", length(fs), " in ", round(1000t; digits = 1), " ms"); foreach(f -> println("  ", f.what, " ", f.why), fs)
end
