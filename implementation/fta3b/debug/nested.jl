# debug: the record query on `nested` (why no session site)
using TraitWorld
const CC = Base.Compiler
struct Holder
    data::AbstractVector
end
sink(x) = x
total(h::Holder) = sum(sink, h.data)
nested(h::Holder) = deeper(h)
deeper(h::Holder) = first(h.data) + 1
world = Base.get_world_counter()
for f in (nested, deeper, total)
    sig = Tuple{typeof(f), Holder}
    mi = CC.specialize_method(only(Base._methods_by_ftype(sig, 1, world)))
    q = TraitWorld._SessionRecords(world)
    r = q(mi)
    println("\n== ", sig, " record: ", r === nothing ? "none" : "rows $(length(r.rows))", " on demand ", q.ondemand)
    r === nothing && continue
    for row in r.rows
        ts = [t isa Core.CodeInstance ? (CC.get_ci_mi(t), CC.decode_effects(t.ipo_purity_bits)) : t for t in row.targets]
        println("  pc ", row.pc, " kind ", row.kind, " flags ", row.flags, " below ", row.below, " callee ", row.callee, " origin ", row.origin, " -> ", ts)
    end
    println("  result origins: ", r.result)
    s = TraitWorld._record_sites(sig, world)
    println("  sites: ", [(x.kind, x.call, x.cause) for x in s.sites], " read ", s.read)
end
