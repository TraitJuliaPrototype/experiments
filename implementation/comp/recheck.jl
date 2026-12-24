# recheck.jl <late> : the whole check of Numerics in a session that has loaded `late`: does its verdict change by a load? (Not the entries that ended alone: compose.jl.)
using TraitWorld, Numerics
ARGS[1] == "none" || Core.eval(Main, :(import $(Symbol(ARGS[1]))))
r = Base.invokelatest(check_bounds, Numerics); bad = [v for v in r.verdicts if v.verdict !== :pass]
println("RECHECK\tNumerics after ", ARGS[1], "\tpass ", length(r.verdicts) - length(bad), " of ", length(r.verdicts), "\t", round(r.seconds; digits = 1), " s")
for v in bad, f in first(v.faults, 4); println("   ", v.method.name, ":", v.method.line, "\t", v.verdict, "\t", f.kind, "\t", f.line, "\t", first(replace(string(f.what), r"\s+" => " ", "TraitWorld.StandIns." => ""), 260)); end
