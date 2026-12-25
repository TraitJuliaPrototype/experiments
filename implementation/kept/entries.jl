# entries.jl: the verdicts of the programs of the ports and the applications (../w135/apps, the target program, a second one), each asked for in
# one session one after another, then again in the other order: one side of the comparison (sides.jl, `entries.sh`).
const FIRST = true
include(joinpath(@__DIR__, "session.jl")); include(joinpath(@__DIR__, "sides.jl"))
const programs = Any["target" => M1, "second" => M2]
for a in ("hello", "table", "plot", "plot_plain", "csvdf", "report", "ode")
    try
        m = Module(Symbol(a)); Core.eval(m, :(include(x) = Base.include($m, x)))
        redirect_stdout(() -> Base.include(m, joinpath(@__DIR__, "..", "w135", "apps", a * ".jl")), devnull)
        push!(programs, a => Base.signature_type(Base.invokelatest(getglobal, m, :main), (Vector{String},)))
    catch e; println("not read: ", a, ": ", first(replace(sprint(showerror, e), '\n' => ' '), 160)); end
end
for (n, s) in programs; before_question(); (r, t) = ask(s); answer(n, r, t); println(isfullytyped(r) ? "accepted " : "refused ", t, " ms ", n); end
for (n, s) in reverse(programs); before_question(); (r, t) = ask(s); answer(n * ", again", r, t); println(isfullytyped(r) ? "accepted " : "refused ", t, " ms ", n, ", again"); end
