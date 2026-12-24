# the faults of Numerics' entries that do not pass once ARGS[1] (packages) are loaded: the end of each message
using TraitWorld, Numerics
for p in split(ARGS[1], ","); Core.eval(Main, :(import $(Symbol(p)))); end
r = check_bounds(Numerics)
for v in r.verdicts; v.verdict === :pass && continue
    for f in v.faults; s = replace(string(f.what), "TraitWorld.StandIns." => ""); println(v.method.name, ":", v.method.line, "\t", f.kind, " ", f.line, "\t", length(s) > 700 ? first(s, 120) * " … " * last(s, 560) : s); end
end
println(count(v -> v.verdict === :pass, r.verdicts), " of ", length(r.verdicts))
