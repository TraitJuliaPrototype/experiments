# E-921, the small program: each way a member comes to a place (prog/callback.jl)
include("onepass.jl"); include("prog/callback.jl")
for r in check_bounds(Relax).verdicts
    println(rpad(sh(string(r.method.name, " ", Base.unwrap_unionall(r.sig).parameters[2:end]), 100), 102), r.verdict, "  ", join([sh(f.what, 140) for f in first(r.faults, 2)], " | "))
end
for (f, x) in CASES
    println("\nsession: ", f(x)); compare(string(f), Tuple{typeof(f),typeof(x)}; detail = 12)
end
