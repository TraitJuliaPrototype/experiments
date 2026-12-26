# member-ends.jl <P> <late> : the kept verdicts of P that end when the package `late` is loaded: each entry with every question of it whose answer changed, and
# whether the entry's compiled code ends too (its cached instances that hold before the load, and after).
using TraitWorld
const B = TraitWorld.Bounds; P = Base.require(Main, Symbol(ARGS[1]))
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld.StandIns." => ""), n)
function cis(m); out = Core.CodeInstance[]
    for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; ci = mi.cache
        while true; ci.max_world == typemax(UInt) && push!(out, ci); isdefined(ci, :next) || break; ci = ci.next; end; end
    return out
end
function main()
    B.decide!(P); K = B.kept_of(P); w0 = Base.get_world_counter(); e0 = B.ended_entries(K)[1]
    before = IdDict(e.method => cis(e.method) for e in K.entries); all0 = Any[]; Base.visit(m -> (m isa Method && Base.moduleroot(m.module) === P && append!(all0, cis(m)); nothing), Core.methodtable)
    Core.eval(Main, :(import $(Symbol(ARGS[2])))); Base.invokelatest(after, K, before, all0, e0)
end
function after(K, before, all0, e0)
    B.decide!(P); w = Base.get_world_counter(); gone(cs) = count(ci -> ci.max_world != typemax(UInt), cs)
    ended = filter(e -> !any(x -> x.method === e.method && x.rests == e.rests, e0), B.ended_entries(K)[1])
    println("ENDS\t", ARGS[1], " after ", ARGS[2], "\tentries whose verdict ended ", length(ended), " (", length(e0), " ended before the load)\tcompiled instances of the package that ended ", gone(all0), " of ", length(all0))
    for e in ended
        qs = unique(string(q.kind, " ", one(q.a, 200), "  was ", one(q.answer, 90), "  now ", one(B.answer_of(q.kind, q.a, q.b, w), 130)) for q in K.asks[e.rests] if !B.same_answer(q.answer, B.answer_of(q.kind, q.a, q.b, w)))
        println("ENTRY\t", e.method.name, ":", e.method.line, "\tits instances ended ", gone(before[e.method]), " of ", length(before[e.method])); for q in qs; println("   ", q); end
    end
end
main()
