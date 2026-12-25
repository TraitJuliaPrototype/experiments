# jitprof.jl (J2): 1500 trivial functions compiled one at a time, to be sampled by perf: where the 2 ms go.
fs = [Core.eval(Main, :($(Symbol("f", i))(x) = x + $i)) for i in 1:1500]
for f in fs; Base.invokelatest(f, 1); end
