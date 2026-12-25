# A session that runs the files put into a directory, one after another, each in a module of its own (questions to the check in one warm session).
using TraitWorld, TraitDifferentialEquations
using TraitWorld.Bounds
const DIR = ARGS[1]
println("ready"); flush(stdout)
while true
    for f in sort(filter(endswith(".jl"), readdir(DIR; join = true)))
        o = f[1:end-3] * ".out"; isfile(o) && continue
        open(o * ".part", "w") do io
            redirect_stdio(stdout = io, stderr = io) do
                t = time()
                try Base.invokelatest(Base.include, Module(:Q), f) catch e; Base.invokelatest(showerror, stdout, e); println() end
                println("[", round(time() - t; digits = 1), " s]")
            end
        end
        mv(o * ".part", o)
    end
    isfile(joinpath(DIR, "stop")) && break
    sleep(0.3)
end
