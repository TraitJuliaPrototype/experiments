# ODECore's FunctionVectorEventCallback constructor entry: refused at ne3 (convert(Int, a box) outside every declared
# signature), passing at ne4: its calls traced, and its typed code at the check signature
using TraitWorld, ODECore
const B = TraitWorld.Bounds
ms = [m for m in TraitWorld.package_entries(ODECore) if m.name === :FunctionVectorEventCallback]
println(length(ms), " entries: ", ms)
B.TRACE[] = true
r = check_bounds(ODECore; ms)
for v in r.verdicts
    println("VERDICT ", v.verdict, " rt=", v.rt, " sig=", v.sig)
    for f in v.faults; println("  FAULT ", f.kind, ": ", first(string(f.what), 300)); end
    for c in v.record; println("  CALL ", c.kind, " ", first(string(c.sig), 250)); end
end
