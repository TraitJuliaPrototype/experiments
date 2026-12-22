# ne8b (E-773): what keeping a verdict and asking whether it holds cost in one process, warm, over each core's entries that
# pass (neither core passes as a whole). It is also the cost of finding 415's remedy, the record kept in a session.
#     tools-local/onnode.sh -c 2 -t 20:00 -m 12G -- bash wt/ne8b-exp/implementation/ne8b/keepcost.sh <label>
using TraitWorld
const B = TraitWorld.Bounds
include(ARGS[1])
@eval using ODECore
for M in (Base.invokelatest(getglobal, Main, :TableCore), Base.invokelatest(getglobal, Main, :ODECore))
    r = B.check_bounds(M)
    ms = Method[v.method for v in r.verdicts if v.verdict === :pass]
    timed(f) = minimum((t = time_ns(); f(); (time_ns() - t) / 1e6) for _ in 1:7)
    B.check_bounds(M; ms, keep = B.Kept())
    plain = timed(() -> (B.reset!(); B.check_bounds(M; ms)))
    keep = timed(() -> (B.reset!(); B.check_bounds(M; ms, keep = B.Kept())))
    K = B.Kept(); B.check_bounds(M; ms, keep = K)
    B.ended_entries(K)
    empty!(B.LOOKUPS)
    t = time_ns(); e = B.ended_entries(K); cold = (time_ns() - t) / 1e6
    hold = timed(() -> B.ended_entries(K))
    kinds = [string(count(q -> q.kind === k, K.asks), " ", k) for k in unique(q.kind for q in K.asks)]
    println(nameof(M), ": ", length(ms), " of ", length(r.verdicts), " entries pass; the check ", round(plain; digits = 1), " ms, keeping too ",
            round(keep; digits = 1), " ms; whether they hold: ", round(cold; digits = 2), " ms with no lookup cached, ", round(hold; digits = 3), " ms after; ",
            join(kinds, ", "), "; ", length(e), " ended; ", count(x -> !x.sure, K.entries), " not sure")
    for x in e, i in x.rests
        q = K.asks[i]
        B.same_answer(q.answer, B.answer_of(q.kind, q.a, q.b, Base.get_world_counter())) || println("  ended: ", x.method.name, ": ", q.kind, " ", first(string(q.a), 120))
    end
end
