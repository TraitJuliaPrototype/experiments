# m424 (E-790): how each condition of cases.jl is answered while the pair is no member, and with it: "raise" where the
# application is folded to its raise with the absence's edge, "const" where to the type with the membership's edge, "run"
# where it is left to the run.      bodies.jl
include("probe.jl")
kind(f, T) = (r = only(Base.invokelatest(code_typed, f, (T,))); r.second === Union{} ? "raise" : any(s -> s isa Expr && s.head === :call && s.args[1] isa GlobalRef && s.args[1].name === :apply_type || s isa Expr && occursin("apply_type", string(s)), r.first.code) ? "run" : "const")
for c in sort!(collect(keys(CASES)))
    M = fresh(); d, b, m = CASES[c]; run(s) = Base.invokelatest(include_string, M, s)
    run(d); run("f(x::HT) = $b"); f = run("f"); T = run("HT")
    a = kind(f, T); run("@implement Q $m"); println(rpad(c, 14), " no member: ", rpad(a, 6), " member: ", kind(f, T))
end
