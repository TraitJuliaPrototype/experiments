# a row's entries through the bounds check, with the record of each call (debugging)
using TraitWorld
r = Base.include(Module(), ARGS[1])
include_string(Main, replace(r.package, "@enforce_fully_typed " => ""))
for m in eachmatch(r"module (\w+)\n(.*?)\nend\n"s, r.package)
    occursin("@enforce_fully_typed", m.captures[2]) || continue
    M = getglobal(Main, Symbol(m.captures[1]))
    rep = Base.invokelatest(check_bounds, M)
    for v in rep.verdicts
        println(v.method.name, " at ", v.sig, ": ", v.verdict, ", returns ", v.rt)
        for c in v.record; println("   row ", c.pc, " ", c.kind, " ", c.sig); end
        for f in v.faults; println("   fault ", f.kind, ": ", f.what); end
    end
end
