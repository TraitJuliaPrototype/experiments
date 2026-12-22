# ne8 (E-722): what a kept verdict costs, at the size of the two cores: over each core's entries that pass (neither core
# passes as a whole, so neither keeps anything today). In one process, warm: the check alone, the check that keeps, the
# test whether it holds; the kept lookups, code and bindings.
#     julia --project=env keepcost.jl <TableCore.jl>
using TraitWorld
const B = TraitWorld.Bounds
include(ARGS[1])
@eval using ODECore
for M in (Base.invokelatest(getglobal, Main, :TableCore), Base.invokelatest(getglobal, Main, :ODECore))
    r = B.check_bounds(M)
    ms = Method[v.method for v in r.verdicts if v.verdict === :pass]
    timed(f) = minimum((t = time_ns(); f(); (time_ns() - t) / 1e6) for _ in 1:5)
    plain = timed(() -> (B.reset!(); B.check_bounds(M; ms)))
    keep = timed(() -> (B.reset!(); B.check_bounds(M; ms, keep = B.Kept())))
    K = B.Kept(); B.check_bounds(M; ms, keep = K)
    hold = timed(() -> B.ended_entries(K))
    empty!(B.LOOKUPS)
    t = time_ns(); e = B.ended_entries(K); cold = (time_ns() - t) / 1e6
    println(nameof(M), ": ", length(ms), " of ", length(r.verdicts), " entries pass; the check ", round(plain; digits = 1), " ms, keeping ", round(keep; digits = 1),
            " ms; whether they hold: ", round(cold; digits = 2), " ms the first time, ", round(hold; digits = 3), " ms after; ",
            length(K.lookups), " lookups, ", length(K.code), " code instances, ", length(K.bindings), " bindings; ", length(e), " ended; ",
            count(x -> !x.sure, K.entries), " not sure; per entry at most ", maximum(x -> length(x.lookups), K.entries), " lookups; more than the limit: ",
            count(k -> k.answer === nothing, K.lookups))
end
