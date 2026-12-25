# ne8b-review (E-766): the harness of ../ne8b/probe.jl with the review's cases (cases.jl).
# ne8b (E-770), from ../ne8-review's (E-760): one case, in a process of its own: packages loaded from their images, a change, then a module in
# `@enforce_fully_typed` that calls the package's entry. Its answer from the kept verdicts (`image`) is compared with the
# answer after a fresh check, in the same process and so the same final state, of the packages the case names (`fresh`:
# every table of the check emptied, no kept verdict taken).     julia --project=<env> probe.jl <case>
using TraitWorld
const B = TraitWorld.Bounds
one(e) = (s = replace(sprint(showerror, e), r"\s+" => " "); first(s, 700))
const NE8 = isdefined(B, :KEPT)       # (the library before the stage keeps nothing: LIB=wt/ne7-tw)
const N = Ref(0)
function down(uses, body)
    n = N[] += 1
    try include_string(Main, "module D$n\nusing TraitWorld, $uses\n@enforce_fully_typed @trait_module\nexport d\n$body\nend\n"); (true, "")
    catch e; e isa LoadError && (e = e.error); (false, one(e)) end
end
ev(s) = try include_string(Main, s) catch e; e isa LoadError && (e = e.error); println("  (the change raised: ", one(e), ")") end
const ASKED = Dict{Method,Any}()
function fresh(roots)
    for t in (:PASSED, :READ, :RESIDUALS, :KEPT, :WHY, :LOOKUPS, :JRT); isdefined(B, t) && empty!(getglobal(B, t)); end; B.reset!()
    out = String[]
    for r in roots
        ms = r isa Module ? [r] : r[2]; P = TraitWorld._package_root(ms[1])
        ok = true; rd = Base.IdSet{Method}()
        again = hasfield(B.Kept, :refused)     # (as ../ne8b/probe.jl)
        again && (B.KEPT[P] = B.Kept())
        for M in ms
            ms1 = filter(m -> TraitWorld._method_in_table(m, Base.get_world_counter()), Base.invokelatest(TraitWorld.package_entries, M))   # (no deleted method)
            K = again ? B.Kept() : nothing
            x = Base.invokelatest(B.check_bounds, M; ms = ms1, root = P, (NE8 ? (; take = false) : (;))..., (again ? (; keep = K) : (;))...)
            again && Base.invokelatest(B.keep_verdict!, M, x, K)
            ok &= B.passes(x); for v in x.verdicts, m in v.read; push!(rd, m); end
            for v in x.verdicts, f in v.faults; push!(out, string(M, ".", v.method.name, ": ", f.kind, " ", first(string(f.what), 160))); end
        end
        ok && for M in ms
            K2 = B.Kept(); B.check_bounds(M; ms = filter(B.in_table, Base.invokelatest(TraitWorld.package_entries, M)), root = P, keep = K2, take = false)
            for e in K2.entries; ASKED[e.method] = (K2, e); end
        end
        again || (B.PASSED[P] = ok; B.READ[P] = rd; B.RESIDUALS[P] = 0)
    end
    return out
end
g(s::Symbol) = Base.invokelatest(getglobal, Main, s)
const E = "d(x::Int)::Int = e(x)"
const EH = "d(x::HT)::Int = e(x)"
const IMP(T) = "Base.:(==)(a::$T, b::$T)::Bool = a.x == b.x; Base.hash(a::$T, h::UInt)::UInt = hash(a.x, h); @implement Base.Equatable $T"
# name => (packages loaded, the roots a fresh check checks, the change (a string, or several with an answer asked before each), uses, body)
const C = Dict{String,Any}()
c(n, load, roots, change, uses, body) = C[n] = (load, roots, change isa String ? [change] : change, uses, body)
include(joinpath(@__DIR__, get(ENV, "CASES", "cases.jl")))
const CASE = ARGS[1]
if CASE == "list"
    println(join(sort!(collect(keys(C))), " "))
else
    load, roots, changes, uses, body = C[CASE]
    ev("using " * load)
    if startswith(CASE, "interrupt")       # (`Kept()`: the default constructor's call; only the AT-th throws)
        NK = Ref(0); AT = parse(Int, CASE[end:end])
        Core.eval(B, :(Kept() = ($NK[] += 1) == $AT ? throw(InterruptException()) : Kept(true, KeptEntry[], KeptAsk[], IdDict{Any,Any}())))
    end
    ans = nothing
    for s in changes
        w0 = Base.get_world_counter()
        isempty(s) || ev(s)
        global ans = CASE == "oldworld" ? Base.invoke_in_world(w0, down, uses, body) : Base.invokelatest(down, uses, body)
    end
    kept = join(["$(nameof(k)) $((hasfield(typeof(v), :refused) ? isempty(v.refused) : v.passed) ? "passed" : "refused")" for (k, v) in (NE8 ? B.KEPT : ())], ", ")
    n = NE8 ? B.RECHECKED[] : 0
    sure = all(v -> all(e -> e.sure, v.entries), NE8 ? values(B.KEPT) : ())
    held = [string(nameof(k)) => v for (k, v) in B.PASSED]
    # (E-768: the engine's own questions of each entry held, against those a fresh pass asks in the same world: a held entry
    # that asks other questions now read something it did not note)
    OWN = (:subtype, :meet, :passed, :discharged, :residuals, :trusted, :signature)
    qs(K, e) = Set{Any}(Any[q.kind, string(q.a), string(q.b)] for q in K.asks[e.rests] if q.kind in OWN)
    heldq = Dict{Method,Any}(e.method => qs(v, e) for (k, v) in B.KEPT for e in v.entries if e.sure && B.in_table(e.method) && isempty(B.ended_entries(v, [e])))
    fs = fresh([r isa Symbol ? g(r) : (g(r[1]), [Base.invokelatest(getglobal, g(r[1]), s) for s in r[2]]) for r in roots])
    f = Base.invokelatest(down, uses, body)
    wp = [k for (k, v) in held if v && any(((q, w),) -> string(nameof(q)) == k && !w, collect(B.PASSED))]
    flag = ans[1] && !f[1] ? "WRONG ACCEPTANCE" : !ans[1] && f[1] ? "stricter" : isempty(wp) ? "same" : "PASS HELD WRONGLY " * join(wp, " ")
    println("case ", rpad(CASE, 15), " | image ", ans[1] ? "ACCEPTED" : "REFUSED ", " (", n, " again; ", kept, sure ? "" : "; not sure", ") | fresh ", f[1] ? "ACCEPTED" : "REFUSED ", " | ", flag)
    ans[1] || println("    image: ", ans[2]); f[1] || println("    fresh: ", f[2]); foreach(x -> println("    fresh check: ", x), fs)
    for (m, (K2, e)) in ASKED
        haskey(heldq, m) || continue
        a, b = heldq[m], qs(K2, e)
        a == b || println("    ASKS DIFFER ", m.module, ".", m.name, ": only kept ", first(string(collect(setdiff(a, b))), 300), "; only fresh ", first(string(collect(setdiff(b, a))), 300))
    end
end
