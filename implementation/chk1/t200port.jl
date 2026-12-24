# chk1: control for the containers' false refusals that stand: the port with `All{Arithmetic, Comparable}` replaced by a trait under both, nothing else changed.   one.sh t200port.jl <label>
using TraitWorld
Base.with_logger(() -> include("../arch2/tier.jl"), Base.CoreLogging.NullLogger())
s = first(split(read("first/containers/trait.jl", String), "\nmodule TraitHeaps"))
for (l, t) in ("as it is" => s, "a trait under both" => replace(replace(s, "All{Arithmetic, Comparable}" => "Cnt"), "\nusing TraitWorld" => "\nusing TraitWorld\nusing Main.Pre: Cnt"; count = 2))
    Base.with_logger(() -> Core.eval(Main, Meta.parseall("module Pre\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Cnt\n@trait Cnt <: (Arithmetic, Comparable) begin end\nend")), Base.CoreLogging.NullLogger())
    Base.with_logger(() -> include_string(Main, t, "trait.jl"), Base.CoreLogging.NullLogger())
    M = Base.invokelatest(getglobal, Main, :TraitCounters); r = Base.invokelatest(check_bounds, M)
    println(l, " (", count("Cnt", t), " uses of the trait): ", count(v -> v.verdict === :pass, r.verdicts), " of ", length(r.verdicts), " pass")
    for v in r.verdicts, f in v.faults; println("    ", v.method.name, " ", f.kind, " ", f.line, " ", first(string(f.what), 200)); end
end
