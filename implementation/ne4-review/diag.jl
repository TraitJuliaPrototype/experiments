# The review of ne4: each row's package checked by `check_bounds` (the engine compiled in), its verdicts printed with
# the result the pass typed, every fault, residual and the record's kinds; then the program run at run time, where the
# row has one (a raise is printed). The rows' `@enforce_fully_typed` is read as `@warn_not_fully_typed`, the module's
# end with the bounds check (warn mode), so that every package defines.
#     julia --project=<TraitWorld tree> diag.jl <row files...>
using TraitWorld
const B = TraitWorld.Bounds
bounds_engine!(true)
for f in ARGS
    r = Base.include(Module(), f)
    println("=== ", r.id, ": ", r.way)
    src = replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed")
    mods = [m.captures[1] for m in eachmatch(r"module (\w+)\n", src)]
    try
        Base.redirect_stderr(devnull) do
            include_string(Main, src)
        end
    catch e
        println("  defining raised: ", first(sprint(showerror, e), 300)); continue
    end
    for nm in mods
        M = getglobal(Main, Symbol(nm))
        occursin("@warn_not_fully_typed", split(split(src, "module $nm\n")[2], "\nend\n")[1]) || continue
        rep = Base.invokelatest(check_bounds, M)
        for v in rep.verdicts
            println("  ", nm, ".", v.method.name, " at ", v.sig, ": ", v.verdict, ", result ", v.rt)
            for x in v.faults; println("    fault ", x.kind, ": ", first(string(x.what), 200)); end
            for x in v.residuals; println("    residual: ", first(string(x.what), 200)); end
            println("    record: ", join(unique([string(c.kind, " ", first(string(c.sig), 90)) for c in v.record]), "; "))
        end
    end
    if haskey(r, :program)
        include_string(Main, r.program)
        P = getglobal(Main, r.check[2])
        try
            v = Base.invokelatest(getglobal(P, :main), String["a"])
            println("  run time: main([\"a\"]) returned ", repr(v))
        catch e
            println("  run time: main([\"a\"]) raised ", first(sprint(showerror, e), 160))
        end
    end
end
