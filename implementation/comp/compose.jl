# compose.jl <P> <N…> : the kept verdict of package P after the packages N are loaded: the entries whose verdict does not hold, which question changed, and
# what the check says when it reads them again. One process, no check of P before.
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld.StandIns." => "", "TraitWorld.BaseTraits." => ""), n)
P = Base.require(Main, Symbol(ARGS[1])); late = ARGS[2:end]
for n in late; Core.eval(Main, :(import $(Symbol(n)))); end
function main(P, late)
    K = B.kept_of(P)
    K === nothing && return println("NOTKEPT\t", P)
    world = Base.get_world_counter()
    ended = B.ended_entries(K)[1]
    why = Dict{String,Int}()
    for e in ended
        e.sure || (why["not sure"] = get(why, "not sure", 0) + 1; continue)
        for i in e.rests
            q = K.asks[i]
            ok = try B.same_answer(q.answer, B.answer_of(q.kind, q.a, q.b, world)) catch err; false end
            ok || (s = string(q.kind, " ", one(q.a, 150)); why[s] = get(why, s, 0) + 1)
        end
    end
    r = isempty(ended) ? nothing : check_bounds(P; ms = Method[e.method for e in ended], root = P)
    bad = r === nothing ? [] : [v for v in r.verdicts if v.verdict !== :pass]
    println("ROW\t", nameof(P), "\tafter ", join(late, "+"), "\tkept ", length(K.entries), " passed ", (hasfield(typeof(K), :refused) ? isempty(K.refused) : K.passed), "\tended ", length(ended), "\tread again: pass ", r === nothing ? 0 : length(r.verdicts) - length(bad), " not ", length(bad), "\t", r === nothing ? 0.0 : round(r.seconds; digits = 1), " s")
    for (s, n) in first(sort!(collect(why); by = last, rev = true), 6); println("   why\t", n, "\t", s); end
    for v in first(bad, 6); println("   bad\t", v.method.name, ":", v.method.line, "\t", v.verdict, "\t", isempty(v.faults) ? "" : one(v.faults[1].what, 260)); end
end
Base.invokelatest(main, P, late)
