# the first check of a package in a session, and a second one: its time, how much of it compiles the check's own code, and
# (with --trace-compile) which.   PROG=first.jl path.sh first ODECore
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations
M = TraitDifferentialEquations.ODECore
for i in 1:2
    i > 1 && TraitWorld.Bounds.reset!()
    s = @timed Base.invokelatest(TraitWorld.check_bounds, M)
    println("RUN ", i, " ", round(s.time; digits = 2), " s, of it compiling ", round(s.compile_time; digits = 2))
end
