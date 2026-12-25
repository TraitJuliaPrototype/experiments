# reached.jl <edit's signature>: of the code that a check from nothing reaches after an edit (random.jl), what a check with kept code does not, and
# where the way to it ends. TWICE=1: two checks from nothing instead
push!(ARGS, "none"); insert!(ARGS, 1, "debug")
include(joinpath(@__DIR__, "random.jl"))
const BASE = isdefined(TW, :_BUILD_BASE) ? TW._BUILD_BASE : :none
const S = Core.eval(Main, Meta.parse(ARGS[2]))
mi_of(S) = (m = Base._which(S); CC.specialize_method(m.method, m.spec_types, m.sparams))
entry = only(m.method for m in Base._methods_by_ftype(M, 1, Base.get_world_counter()))
reached() = (k = only(c for c in values(TW._CHECKS_KEPT) if c isa CC.ClosedCheck); w = Base.get_world_counter(); m = Base._which(M); mi = CC.specialize_method(m.method, m.spec_types, m.sparams); (k, w, TW._reached_codes(k, mi, w)))
who(ci) = ci.owner === BASE ? "kept" : ci.owner isa CC.ClosedCheck ? "a check $(objectid(ci.owner) % 1000)" : string(ci.owner)
codes_of(e) = (out = String[]; ci = isdefined(e, :cache) ? e.cache : nothing; while ci !== nothing; push!(out, string(who(ci), " ", ci.min_world, ":", ci.max_world, " edges ", length(ci.edges))); ci = isdefined(ci, :next) ? ci.next : nothing; end; out)
if get(ENV, "TWICE", "") == ""
    ask(M); println("after the first check: reached ", length(unique(CC.get_ci_mi.(reached()[3])))); println("at world ", Base.get_world_counter())
    ask(M); println("after the second, no edit: reached ", length(unique(CC.get_ci_mi.(reached()[3])))); println("at world ", Base.get_world_counter())
end
function run()
    twice = get(ENV, "TWICE", "") != ""
    twice && (TW._drop_kept_checks!(); keeping!(false))
    a, _ = ask(M); (k, w, ka) = reached(); info = IdDict{Any,Any}(); for c in ka; push!(get!(() -> Any[], info, CC.get_ci_mi(c)), (c.owner === BASE ? :kept : :own, c.min_world, c.max_world, c)); end
    was = IdDict{Any,Any}(); for c in ka, e in c.edges; e isa Core.CodeInstance && (e = CC.get_ci_mi(e)); e isa Core.MethodInstance && !haskey(info, e) && (was[e] = codes_of(e)); end
    TW._drop_kept_checks!(); keeping!(false)
    b, _ = ask(M); (k, w, fb) = reached()
    F = IdDict{Any,Any}(); for c in fb; push!(get!(() -> Any[], F, CC.get_ci_mi(c)), c); end
    println("same text: ", text(a) == text(b), "; reached kept ", length(info), ", fresh ", length(F), "; only fresh ", count(m -> !haskey(info, m), keys(F)), "; only kept ", count(m -> !haskey(F, m), keys(info)))
    for m in keys(F); haskey(info, m) || length(F) - length(info) > 50 || println("only fresh: ", m); end
    for m in keys(info); haskey(F, m) || println("only kept: ", m); end
    x, y = split(text(a), '\n'), split(text(b), '\n'); foreach(l -> l in y || println("kept    | ", l), x); foreach(l -> l in x || println("nothing | ", l), y)
    aa, bb = [(s.file, s.line, s.call) for s in a.sites], [(s.file, s.line, s.call) for s in b.sites]
    println("sites kept ", length(aa), ", nothing ", length(bb)); foreach(l -> count(==(l), aa) == count(==(l), bb) || println("   site ", l, " kept ", count(==(l), aa), " nothing ", count(==(l), bb)), unique([aa; bb]))
    n = 0
    for (m, cs) in F, c in cs, e in c.edges
        e isa Core.CodeInstance && (e = CC.get_ci_mi(e))
        (e isa Core.MethodInstance && haskey(F, e) && !haskey(info, e) && haskey(info, m)) || continue
        (n += 1) > 12 && break
        println("\n", m, "\n   -> ", e)
        for (o, lo, hi, kc) in info[m]
            println("   caller with kept code: ", o, " ", lo, ":", hi, "  names it: ", any(x -> x === e || x isa Core.CodeInstance && CC.get_ci_mi(x) === e, kc.edges), "  result ", kc.rettype, " against ", c.rettype, ", effects same ", kc.ipo_purity_bits == c.ipo_purity_bits)
        end
        println("      its code then: ", get(was, e, nothing))
    end
end
const w1 = Base.get_world_counter()
Core.eval(Main, edit(mi_of(S))); Base.invoke_in_world(w1, run)
