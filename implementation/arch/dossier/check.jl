# check.jl: the first closed check of the target program in a new session (as `make_executable` asks it), then the same again.
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const TW = TraitWorld
for p in split(read(joinpath(@__DIR__, "session-next.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
sig = Base.signature_type(Base.invokelatest(getglobal, Main, :main), (Vector{String},))
now_() = ccall(:jl_hrtime, UInt64, ()) / 1e9
rows = []
for n in ("the build's Base, read", "the first check", "the same again")
    a = now_(); c0 = Base.cumulative_compile_time_ns()[1]; Base.cumulative_compile_timing(true)
    n == "the build's Base, read" ? TW._build_base() : TW.fully_typed_by_type(sig; beside = TW._beside_main())
    b = now_(); Base.cumulative_compile_timing(false)
    push!(rows, (n, b - a, 0, "ok", a)); println(n, ": ", round(b - a; digits = 2), " s, of it compiling ", round((Base.cumulative_compile_time_ns()[1] - c0) / 1e9; digits = 2))
end
open(ARGS[1], "w") do io; println(io, "input\tseconds\tcompiled\tstatus\tbegin"); for r in rows; println(io, join(r, '\t')); end; end
