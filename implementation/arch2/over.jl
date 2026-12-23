# The library's own test of a declared bound refuses `over` of Statistics' port in a strict trait module: does the call at the box raise?
using TraitWorld
Base.with_logger(() -> (include("tier.jl"); include("stats/trait.jl")), Base.CoreLogging.NullLogger())
const TS = TraitStatistics
x = Dynamic{TS.FloatLike}(6.0); y = Dynamic{TS.FloatLike}(6.0f0)
for (n, f) in ("over(box, 2)" => () -> TS.over(x, 2), "over(box of Float32, 2)" => () -> TS.over(y, 2), "oftype(box, 2)" => () -> oftype(x, 2), "over(6.0, 2)" => () -> TS.over(6.0, 2))
    println("RUN\t", n, "\t", try r = f(); string(repr(r)[1:min(end, 100)], " :: ", typeof(r)) catch e; first("RAISES " * replace(sprint(showerror, e), "\n" => " "), 300) end)
end
# ... reached from the public entries, which the engine passes
bx = Dynamic{TS.FloatLike}
for (n, f) in ("middle(box)" => () -> TS.middle(x), "middle(box, box)" => () -> TS.middle(x, x), "mean(Vector of boxes)" => () -> TS.mean(bx[x, x]), "mean(Vector{Float64})" => () -> TS.mean([6.0, 6.0]),
               "middle(Vector of boxes)" => () -> TS.middle(bx[x, x]), "var(Vector of boxes)" => () -> TS.var(bx[x, x]), "median!(Vector of boxes)" => () -> TS.median!(bx[x, x]))
    println("RUN\t", n, "\t", try r = f(); string(repr(r)[1:min(end, 100)], " :: ", typeof(r)) catch e; first("RAISES " * replace(sprint(showerror, e), "\n" => " "), 300) end)
end
const ENTRIES = Base.invokelatest(TraitWorld.check_bounds, TS)
for v in ENTRIES.verdicts; v.method.name in (:middle, :mean, :var, :median!) && println("VERDICT\t", v.verdict, "\t", v.sig, "\t", v.method.line); end
