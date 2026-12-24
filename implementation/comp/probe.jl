# probe.jl <file> : the verdict of each entry of the module P in the file, with all its faults. Every function f<n> is exported.
using TraitWorld
include(ARGS[1])
for n in names(P; all = true); occursin(r"^f\d", string(n)) && Core.eval(P, Expr(:export, n)); end
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld.StandIns." => "", "TraitWorld.BaseTraits." => "", "Main.P." => ""), n)
r = Base.invokelatest(check_bounds, P)
for v in r.verdicts
    println("V\t", v.method.line, "\t", v.verdict, "\t", v.method.name, "\t", v.sig === nothing ? "" : one(join(Base.unwrap_unionall(v.sig).parameters[2:end], ", "), 200), "\treturns ", one(v.rt, 120))
    if get(ENV, "RESID", "0") == "1"
        for f in unique(f -> (f.kind, string(f.what), f.line), v.residuals); println("   S\t", f.kind, "\t", f.line, "\t", one(f.what, 300)); end
        for o in unique(string, v.obligations); println("   O\t", one(o, 300)); end
    end
    v.verdict === :pass && continue
    for f in unique(f -> (f.kind, string(f.what), f.line), v.faults); s = one(f.what, 100000); println("   F\t", f.kind, "\t", f.line, "\t", length(s) > 700 ? first(s, 350) * " … " * last(s, 350) : s); end
end
# what runs, where the probe asks: `const RUNS = [() -> …]` in P
if isdefined(P, :RUNS)
    for (i, f) in enumerate(P.RUNS); println("RUN\t", i, "\t", try repr(Base.invokelatest(f)) catch e; "raises " * one(sprint(showerror, e), 300) end); end
end
