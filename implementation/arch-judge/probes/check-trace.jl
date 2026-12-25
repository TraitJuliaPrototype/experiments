# check-trace.jl (J3): dossier/check.jl, and the lines `--trace-compile` wrote during the first check.
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const TW = TraitWorld
const DOSSIER = "/p/projects/coen/julia-trait-bound/wt/judge-exp/implementation/arch/dossier"
for p in split(read(joinpath(DOSSIER, "session-next.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
sig = Base.signature_type(Base.invokelatest(getglobal, Main, :main), (Vector{String},))
now_() = ccall(:jl_hrtime, UInt64, ()) / 1e9
nlines() = isfile(ARGS[2]) ? countlines(ARGS[2]) : 0
marks = Int[]
for n in ("the build's Base, read", "the first check", "the same again")
    push!(marks, nlines())
    a = now_(); c0 = Base.cumulative_compile_time_ns()[1]; Base.cumulative_compile_timing(true)
    n == "the build's Base, read" ? TW._build_base() : TW.fully_typed_by_type(sig; beside = TW._beside_main())
    b = now_(); Base.cumulative_compile_timing(false)
    println(n, ": ", round(b - a; digits = 2), " s, of it compiling ", round((Base.cumulative_compile_time_ns()[1] - c0) / 1e9; digits = 2))
end
push!(marks, nlines())
lines = readlines(ARGS[2])
during = lines[marks[2]+1:marks[3]]
ms(l) = (m = match(r"#=\s*([0-9.]+) ms", l); m === nothing ? 0.0 : parse(Float64, m[1]))
println("lines written before the checks: ", marks[1], "; during the build's Base: ", marks[2] - marks[1], "; during the first check: ", length(during), ", ", round(sum(ms, during; init = 0.0)), " ms; during the same again: ", marks[4] - marks[3])
# by the module of the function compiled, and by whether the signature names a type of the compiler
bucket(l) = occursin("Compiler.", l) ? "names Compiler" : occursin("TraitWorld", l) ? "names TraitWorld" : occursin("Main.", l) ? "names Main" : "other (Base, packages)"
for b in ("names Compiler", "names TraitWorld", "names Main", "other (Base, packages)")
    ls = filter(l -> bucket(l) == b, during)
    println("  ", rpad(b, 26), length(ls), " instances, ", round(sum(ms, ls; init = 0.0)), " ms")
end
println("the 60 largest:")
for l in sort(during; by = ms, rev = true)[1:min(60, length(during))]
    println("  ", first(l, 330))
end
