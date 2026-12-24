# the first check of a package in a session, and a second one: its time, how much of it compiles the check's own code, and
# (with --trace-compile) which.   PROG=first.jl path.sh first ODECore
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations
M = TraitDifferentialEquations.ODECore
seen() = haskey(ENV, "JULIA_TC") ? countlines(ENV["JULIA_TC"]) : 0       # (the trace's lines so far)
for i in 1:2
    a = seen()
    i > 1 && TraitWorld.Bounds.reset!()
    s = @timed Base.invokelatest(TraitWorld.check_bounds, M)
    println("RUN ", i, " ", round(s.time; digits = 2), " s, of it compiling ", round(s.compile_time; digits = 2), ", the trace's lines ", a + 1, " to ", seen())
end
