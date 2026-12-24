# script.jl <directory>: the target session's definitions given as `session`, without a prompt; quick builds, timed. ARMS: build edit build …
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const inputs = String[]
for p in split(read(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 the binary") && break
    push!(inputs, body); startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
edit = "function decay!(du, u, p, t)\n    @. du = -p * u / (1 + u / 21)\n    nothing\nend"
k = 0
for a in split(get(ENV, "ARMS", "build again edit build"))
    if a == "edit"
        global k += 1; e = replace(edit, "21" => string(21 + k)); include_string(Main, e, "REPL[1]"); push!(inputs, e)
    elseif a == "wait"
        while TraitWorld._find_prepared(TraitWorld._roots((:session, inputs))) === nothing; sleep(1); end
    else
        t = @elapsed Base.invokelatest(make_executable, Base.invokelatest(getglobal, Main, :main), joinpath(ARGS[1], a == "bundle" ? "given" : "decay"); quick = true, session = inputs, bundle = a == "bundle")
        println(a, ": ", round(t; digits = 2), " s"); 
    end
end
