# pkgs.jl <first> <second>: the pair loaded in this order; the verdicts after, the call, and the build's answer
using TraitWorld; const TW = TraitWorld; const B = TW.Bounds
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
sh(e) = first(replace(sprint(showerror, unwrap(e)), r"\s+" => " "), 300)
for n in ARGS; try; Core.eval(Main, :(using $(Symbol(n)))); println("  ", n, " loads"); catch e; println("  ", n, " FAILS ", sh(e)); end; end
function main()
    for n in ("PkA", "PkB"); isdefined(Main, Symbol(n)) || continue; M = getglobal(Main, Symbol(n)); try; r = check_bounds(M); println("  now ", n, ": ", all(v -> v.verdict === :pass, r.verdicts) ? "all pass" : join([string(v.method.name, " ", v.verdict, " ", first(string(first(v.faults).what), 200)) for v in r.verdicts if v.verdict !== :pass], " | ")); catch e; println("  now ", n, ": ", sh(e)); end; end
    x = PkB.mk(); x = isdefined(PkA, :H) ? PkA.H{Int}(x) : x
    println("  run ", try repr(PkA.f(x)) catch e; "RAISES " * sh(e) end)
    println("  build ", try a = B.ask_build(Tuple{typeof(PkA.f), typeof(x)}, Base.get_world_counter(), TW._build_base()); string(a.state, " ", a.state === :builds ? "" : first(string(a.why), 200)) catch e; "raises " * sh(e) end)
end
Base.invokelatest(main)
