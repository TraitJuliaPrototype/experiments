# m305 (W-196, E-626): run one probe case (cases/<case>.jl) in this process: its root call, then the members of `Grow`
# the library holds an answer for. With JULIA_MEMBER_CHECKS_REPORT=2 the runtime prints, on stderr, each decision on a
# member noted with no answer (the trace `oracle.jl` reads), and at exit the counts.
#     julia --project=<TraitWorld> run_case.jl <case>
const CASE = ARGS[1]
include(joinpath(@__DIR__, "cases", "common.jl"))
include(joinpath(@__DIR__, "cases", CASE * ".jl"))
println("case $CASE: start"); flush(stdout)
t = time()
try
    v = Base.invokelatest(act)
    println("value: ", v)
catch err
    msg = replace(sprint(showerror, err), '\n' => ' ')
    println("raised: ", typeof(err), ": ", first(msg, 400))
end
println("time: ", round(time() - t, digits = 2), " s")
for (T, a) in sort!(answers(); by = x -> length(string(x[1])))
    println("answer: ", T, " ", a)
end
println("case $CASE: done"); flush(stdout)
