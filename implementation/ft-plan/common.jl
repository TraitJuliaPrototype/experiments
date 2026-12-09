# Probes for the implementation plan of the fully typed packages design (2026-12-09). Read-only: no code changed.
using TraitWorld
const CC = Base.Compiler
const V = CC.TrimVerifier
# the closed check's raw list for an entry: (warn, error) pairs, as `fully_typed` reads it before dropping warnings
function raw(f, argtypes)
    sig = Base.signature_type(f, argtypes)
    base = TraitWorld._build_base()
    world = Base.get_world_counter()
    ms = Base._methods_by_ftype(sig, 1, world)
    (ms isa Vector && length(ms) == 1) || return nothing
    mi = CC.specialize_method(ms[1])
    got = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base))
    return got[1], world
end
# a warning of the verifier (a call that only raises), classified: does any method apply at the types known?
function classify_warn(e, world)
    e isa V.CallMissing || return (:other, sprint(show, e))
    st = e.codeinfo.code[e.stmtidx]
    Meta.isexpr(st, :(=)) && (st = st.args[2])
    txt = first(replace(sprint(io -> V.verify_print_stmt(io, e.codeinfo, e.sptypes, e.stmtidx)), "\n" => " "), 200)
    Meta.isexpr(st, :call) || return (:other, txt)
    ts = Any[CC.widenconst(CC.argextype(a, e.codeinfo, e.sptypes)) for a in st.args]
    tt = try Tuple{ts...} catch; return (:other, txt) end
    ms = try Base._methods_by_ftype(tt, -1, world) catch; nothing end
    n = ms isa Vector ? length(ms) : -1
    conc = all(t -> isconcretetype(t) || t <: Type, ts)
    return (n == 0 ? (conc ? :nomethod_concrete : :nomethod_abstract) : n < 0 ? :lookup_failed : :has_methods, string(txt, "   [", n, " methods]"))
end
function rep(name, f, argtypes; show_warns = 3)
    try
        r = fully_typed(f, argtypes)
        got = raw(f, argtypes)
        errs, world = got === nothing ? (Any[], UInt(0)) : got
        warns = [(classify_warn(e, world)) for (w, e) in errs if w]
        nm = count(x -> x[1] === :nomethod_concrete, warns)
        println("== ", name, " | closed: ", isfullytyped(r), " | session: ", isfullytyped(r; session = true),
                " | refusals: ", length(r.refusals), " | must-throw warnings: ", length(warns), " (no method at concrete types: ", nm, ")",
                " | result: ", r.result)
        for x in r.refusals[1:min(end, 2)]; println("     REFUSAL ", first(replace(x, "\n" => " "), 220)); end
        k = 0
        for (c, t) in warns
            c === :nomethod_concrete || continue
            (k += 1) > show_warns && break
            println("     NOMETHOD ", t)
        end
        k = 0
        for (c, t) in warns
            c === :nomethod_concrete && continue
            (k += 1) > show_warns && break
            println("     WARN(", c, ") ", t)
        end
    catch e
        println("== ", name, " | ERROR ", first(sprint(showerror, e), 400))
    end
    flush(stdout)
end
