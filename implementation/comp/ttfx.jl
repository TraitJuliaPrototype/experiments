# ttfx.jl : in a fresh session: the time to load the program's package, to its first result and to the second one; TraitWorld's entries read again
const T0 = time(); using Lab; const T1 = time()
tw = get(Base.loaded_modules, Base.PkgId(Base.UUID("7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"), "TraitWorld"), nothing)
# (QUIET=1: the reports behind the warnings of code that leaves a call to run time are not made: what the code itself costs)
get(ENV, "QUIET", "") == "1" && Core.eval(tw, :(_ft_error(mi::Core.MethodInstance) = nothing))
c0 = Base.cumulative_compile_time_ns()[1]; Base.cumulative_compile_timing(true); const T2 = time()
a = Base.invokelatest(report, TEXT); const T3 = time(); c = (Base.cumulative_compile_time_ns()[1] - c0) / 1e9; b = Base.invokelatest(report, TEXT); const T4 = time()
r3(x) = rpad(round(x; digits = 3), 6)
println("TTFX\tload ", r3(T1 - T0), "\tfirst ", r3(T3 - T2), "\t(compile ", r3(c), ")\tsecond ", r3(T4 - T3), "\ttotal ", r3(T1 - T0 + T3 - T2), "\tentries read again ", tw === nothing ? "-" : tw.Bounds.RECHECKED[], "\t", a == b)
