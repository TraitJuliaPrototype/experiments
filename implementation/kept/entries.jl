# entries.jl: the verdicts of the programs of the ports and the applications (../w135/apps, the target program, a second one), each asked for in
# one session after another, with what earlier checks left; then each from nothing. OUT=file: the verdicts. One line each.
const FIRST = true
include(joinpath(@__DIR__, "session.jl"))
const programs = Any["target" => M1, "second" => M2]
for a in ("hello", "table", "plot", "plot_plain", "csvdf", "report", "ode")
    try
        m = Module(Symbol(a)); Core.eval(m, :(include(x) = Base.include($m, x)))
        redirect_stdout(() -> Base.include(m, joinpath(@__DIR__, "..", "w135", "apps", a * ".jl")), devnull)
        push!(programs, a => Base.signature_type(Base.invokelatest(getglobal, m, :main), (Vector{String},)))
    catch e; println("not read: ", a, ": ", first(replace(sprint(showerror, e), '\n' => ' '), 160)); end
end
kept = Dict(n => ask(s) for (n, s) in programs)
again = Dict(n => ask(s) for (n, s) in reverse(programs))
TW._KEEP_CHECKS[] = false
for (n, s) in programs
    TW._drop_kept_checks!(); r, t = ask(s)
    same = text(kept[n][1]) == text(again[n][1]) == text(r)
    println(same ? "same" : "DIFFERENT", " ", isfullytyped(r) ? "accepted" : "refused", "  kept ", lpad(kept[n][2], 5), " ms, again ", lpad(again[n][2], 4), " ms, from nothing ", lpad(t, 5), " ms  ", n)
    haskey(ENV, "OUT") && open(io -> println(io, n, "\n", text(kept[n][1])), ENV["OUT"], n == "target" ? "w" : "a")
end
