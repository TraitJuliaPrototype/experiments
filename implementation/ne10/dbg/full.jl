# every fault of a core's check, whole: full.jl <TableCore.jl> tablecore|odecore [pattern]
using TraitWorld
const B = TraitWorld.Bounds
M = ARGS[2] == "tablecore" ? (include(ARGS[1]); TableCore) : (@eval(using ODECore); ODECore)
r = Base.invokelatest(B.check_bounds, M)
for v in r.verdicts, f in v.faults
    s = string(v.method.name, " ", v.method.nargs, " | ", f.kind, ": ", f.what, " (", f.file, ":", f.line, ")")
    (length(ARGS) < 3 || occursin(ARGS[3], s)) && println(s)
end
