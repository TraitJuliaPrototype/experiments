# The review of FT-S3, probe W: the package check run three times in one session, no profiler, no redefinition:
# wall, GC and compile time of each run (Base.cumulative_compile_time_ns: JIT compilation, inference of compiled code).
#     julia --project=<env> timed.jl <package> <module> <runs>
pkg, modname, runs = ARGS[1], ARGS[2], parse(Int, ARGS[3])
using TraitWorld
@eval using $(Symbol(pkg))
P = getfield(@__MODULE__, Symbol(pkg))
M = Symbol(pkg) == Symbol(modname) ? P : getfield(P, Symbol(modname))
println("probe W: ", M, "; julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
Base.cumulative_compile_timing(true)
for k in 1:runs
    c0 = Base.cumulative_compile_time_ns()
    st = @timed TraitWorld.check_fully_typed(M; own = true)
    c1 = Base.cumulative_compile_time_ns()
    println("run ", k, ": ", round(st.time; digits = 2), " s; gc ", round(st.gctime; digits = 2), " s; compile ",
            round((c1[1] - c0[1]) * 1e-9; digits = 2), " s (recompile ", round((c1[2] - c0[2]) * 1e-9; digits = 2), " s); allocated ",
            round(st.bytes / 2^30; digits = 2), " GiB; fully typed ", isfullytyped(st.value))
end
