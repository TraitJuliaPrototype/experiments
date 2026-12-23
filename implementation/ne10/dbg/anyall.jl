# six wrong acceptances of the fuzz that e5e2a9a has not
using TraitWorld
const B = TraitWorld.Bounds
i = 0
for ex in ("all(+, \"a\")", "any((), \"a\")", "any(\"a\", \"a\")", "any(nothing, \"12\")", "all(String, \"a\")", "any(x -> push!(Int[], x), \"a\")")
    global i += 1
    M = Module(Symbol(:M, i)); Core.eval(M, :(using TraitWorld)); Core.eval(M, Meta.parse("e() = $ex"))
    r = Base.invokelatest(B.check_bounds, M; ms = [only(methods(M.e))], root = M)
    println(ex); for v in r.verdicts; println("   ", v.verdict, " ", v.rt); for f in v.faults; println("      ", f.kind, " ", first(string(f.what), 200)); end; end
end
