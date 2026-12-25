# a dependency asked in the session before its dependent: is the dependent's verdict the same?
using TraitWorld, TraitTables, TraitCSV, TraitMakie
const B = TraitWorld.Bounds
n(r) = (count(v -> v.verdict === :pass, r.verdicts), length(r.verdicts))
println("TableCore first: ", n(check_bounds(TraitTables.TableCore))); @show get(B.PASSED, TraitTables, nothing) haskey(B.KEPT, TraitTables) haskey(B.READ, TraitTables)
r = check_bounds(TraitCSV.CSVCore); println("CSVCore then: ", n(r)); for v in r.verdicts, f in v.faults; println("  ", v.method.name, " ", first(string(f.what), 600)); end
@show get(B.PASSED, TraitTables, nothing)
println("WHY ", string(get(B.WHY, TraitTables, "")), " entries ended: ", B.RECHECKED[])
for (P, K) in B.KEPT; println(P, " kept.passed=", K.passed, " PASSED=", get(B.PASSED, P, nothing)); end
