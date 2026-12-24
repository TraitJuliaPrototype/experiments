# first.jl <directory> [warm]: the parts of a session's first quick build. `warm`: the check has run before on another small program,
# so that the compiler's own code for the check is compiled; the difference is what Julia's image could hold.
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const inputs = String[]
for p in split(read(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 the binary") && break
    push!(inputs, body); startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
main_ = Base.invokelatest(getglobal, Main, :main)
module Other
    struct P; x::Float64; end
    other(args::Vector{String}) = (for a in args; println(P(parse(Float64, a)), " ", [1, 2]); end; 0)
end
compiled() = Base.cumulative_compile_time_ns()[1]
function part(f, name)
    c, g, t = compiled(), Base.gc_num(), time_ns()
    r = f()
    ns = time_ns() - t
    println(rpad(name, 42), lpad(round(Int, ns / 1e6), 6), " ms, of it compiling ", round(Int, (compiled() - c) / 1e6), ", collecting ", round(Int, Base.GC_Diff(Base.gc_num(), g).total_time / 1e6))
    return r
end
Base.cumulative_compile_timing(true)
"warm" in ARGS && part(() -> fully_typed(Other.other, (Vector{String},)), "(the check of another program)")
part(() -> Base.infer_return_type(main_, Tuple{Vector{String}}), "what `main` returns")
part(() -> TraitWorld._build_base(), "the build's Base, read")
part(() -> TraitWorld.fully_typed_by_type(Base.signature_type(main_, (Vector{String},)); beside = TraitWorld._error_report()), "the check")
part(() -> TraitWorld._quick_statements(Any[Base.signature_type(main_, (Vector{String},)); TraitWorld._error_report()]), "its instances as statements")
part(() -> Base.invokelatest(make_executable, main_, joinpath(ARGS[1], "decay"); quick = true, session = inputs), "a whole build after that")
