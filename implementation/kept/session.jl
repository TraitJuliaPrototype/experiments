# session.jl: the target program (E-972's session, up to its binary) and a second program of the same packages, defined in Main
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
const CC = Core.Compiler
const TW = TraitWorld
for p in split(read(joinpath(@__DIR__, "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
    name, body = split(p, '\n'; limit = 2)
    startswith(name, "7 the binary") && break
    startswith(name, "1 using") && continue
    redirect_stdout(() -> include_string(Main, body, "REPL[1]"), devnull)
end
include_string(Main, """
struct Reading
    name::String
    value::Float64
end
function second(args::Vector{String})
    xs = [Reading(string(a), length(a) / 2) for a in args]
    sort!(xs; by = r -> r.value)
    fig = Figure(); ax = Axis(fig[1, 1]; xlabel = "n")
    lines!(ax, Float64.(1:length(xs)), [r.value for r in xs])
    save("second.png", fig)
    for r in xs; println(r.name, " ", round(r.value; digits = 2)); end
    return 0
end
""", "REPL[2]")
sigof(f) = Base.signature_type(Base.invokelatest(getglobal, Main, f), (Vector{String},))
ask(sig) = (t = time_ns(); r = TW.fully_typed_by_type(sig; beside = TW._beside_main()); (r, round(Int, (time_ns() - t) / 1e6)))
text(r) = sprint(show, MIME("text/plain"), r)
# (what a session reads and loads at its first check is part of it: `ask.jl` leaves it to the check)
base = @isdefined(FIRST) ? nothing : TW._build_base()
include(joinpath(@__DIR__, "patch.jl"))
const M1, M2 = sigof(:main), sigof(:second)
