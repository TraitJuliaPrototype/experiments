# ne8-review (E-760): one case, in a process of its own: packages loaded from their images, a change, then a module in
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
function fresh(roots)
    for t in (:PASSED, :READ, :RESIDUALS, :KEPT, :WHY, :LOOKUPS, :JRT); isdefined(B, t) && empty!(getglobal(B, t)); end; B.reset!()
    out = String[]
    for r in roots
        ms = r isa Module ? [r] : r[2]; P = TraitWorld._package_root(ms[1])
        ok = true; rd = Base.IdSet{Method}()
        for M in ms
            ms1 = filter(m -> TraitWorld._method_in_table(m, Base.get_world_counter()), Base.invokelatest(TraitWorld.package_entries, M))   # (no deleted method)
            x = Base.invokelatest(B.check_bounds, M; ms = ms1, root = P, (NE8 ? (; take = false) : (;))...)
            ok &= B.passes(x); for v in x.verdicts, m in v.read; push!(rd, m); end
            for v in x.verdicts, f in v.faults; push!(out, string(M, ".", v.method.name, ": ", f.kind, " ", first(string(f.what), 160))); end
        end
        B.PASSED[P] = ok; B.READ[P] = rd; B.RESIDUALS[P] = 0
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
TAGS = "@eval RDep const TAG = \"s\""
c("applicable", "RApp", [:RApp], "Base.delete_method(only(methods(RApp.later)))", "RApp", E)
c("applicableB", "RAppB, RPl", [:RAppB], "Base.length(x::HT) = 1", "RAppB, RPl", EH)
c("hasmethod", "RHas, RPl", [:RHas], "Base.length(x::HT) = 1", "RHas, RPl", EH)
c("invoke", "RInv", [:RInv], "@eval RInv h(x) = \"s\"", "RInv", E)
c("invokeD", "RDep, RInvD", [:RDep, :RInvD], "@eval RDep low(x) = \"s\"", "RInvD", E)
c("isa", "RIsa, RPl", [:RIsa], IMP("HT"), "RIsa, RPl", EH)
c("subtype", "RSubt, RPl", [:RSubt], IMP("HT"), "RSubt, RPl", EH)
c("memberdisp", "RMem, RPl", [:RMem], IMP("HT"), "RMem, RPl", EH)
c("getprop", "RDep, RGetp", [:RDep, :RGetp], TAGS, "RGetp", E)
c("getglobal", "RDep, RGetg", [:RDep, :RGetg], TAGS, "RGetg", E)
c("subprop", "RDep, RSubp", [:RDep, :RSubp], "@eval RDep.Sub const X = \"s\"", "RSubp", E)
c("implicit", "RDep, RImp", [:RDep, :RImp], TAGS, "RImp", E)
c("explicit", "RDep, RImx", [:RDep, :RImx], "@eval RDep const EXPT = \"s\"", "RImx", E)
c("fnprop", "RDep, RFnp", [:RDep, :RFnp], "@eval RDep const mid = Returns(\"s\")", "RFnp", E)
c("struct", "RStr", [:RStr], "@eval RStr struct S; x::String; S(x::Int) = new(\"s\"); end", "RStr", E)
c("generated", "RDep, RGen", [:RDep, :RGen], TAGS, "RGen", E)
c("generatedown", "RGeo", [:RGeo], "@eval RGeo const C = \"s\"", "RGeo", E)
c("generateddep", "RDep, RGo", [:RDep, :RGo], TAGS, "RGo", E)
c("chain2", "RDep, RC2", [:RDep, :RC2], "@eval RDep low(x::Int) = \"s\"", "RC2", E)
c("chain2redef", "RDep, RC2", [:RDep, :RC2], "@eval RDep low(x) = \"s\"", "RC2", E)
c("chain2pir", "RC2, RDep, RPir", [:RDep, :RC2], "", "RC2", E)
c("chain2pirfirst", "RPir, RDep, RC2", [:RDep, :RC2], "", "RC2", E)
c("chain3", "RDep, RC2b, RC3", [:RDep, :RC2b, :RC3], "@eval RDep low(x::Int) = \"s\"", "RC3", E)
c("chain3pir", "RC3, RC2b, RDep, RPir", [:RDep, :RC2b, :RC3], "", "RC3", E)
c("chain3pirfirst", "RPir, RDep, RC2b, RC3", [:RDep, :RC2b, :RC3], "", "RC3", E)
c("chain3two", "RDep, RC2b, RC3", [:RDep, :RC2b, :RC3], ["", "@eval RDep low(x::Int) = \"s\""], "RC3", E)
c("chain3twice", "RDep, RC2b, RC3", [:RDep, :RC2b, :RC3], ["@eval RDep low(x::Int) = 1", "@eval RDep low(x::Int) = \"s\""], "RC3", E)
c("chain2const", "RDep, RCt", [:RDep, :RCt], TAGS, "RCt", E)
c("initconst", "RIni, RDep, RCt", [:RDep, :RCt], "", "RCt", E)
c("initprop", "RGetp, RDep, RIni", [:RDep, :RGetp], "", "RGetp", E)
c("initimplicit", "RIni, RDep, RImp", [:RDep, :RImp], "", "RImp", E)
c("foreign", "RFor", [:RFor], ["h2(x) = 1; RFor.classify(x::Int) = h2(x)", "h2(x::Int) = \"s\""], "RFor", E)
c("foreignglobal", "RFor", [:RFor], ["const GG = 1; RFor.classify(x::Int) = GG", "const GG = \"s\""], "RFor", E)
c("foreignone", "RFor", [:RFor], "h2(x) = \"s\"; RFor.classify(x::Int) = h2(x)", "RFor", E)
c("could", "RCo, RPl", [:RCo], "RCo.helper(x::Vector{HT}) = \"s\"", "RCo", "d(x::Vector{Int})::Int = e(x)")
c("could2", "RCo, RPl", [:RCo], ["", "RCo.helper(x::Vector{HT}) = \"s\""], "RCo", "d(x::Vector{Int})::Int = e(x)")
c("couldmem", "RCo, RPl", [:RCo], ["", "RCo.helper(x::Vector{HT}) = \"s\"", IMP("HT")], "RCo", "d(x::Vector{Int})::Int = e(x)")
c("couldmem2", "RCo, RPl", [:RCo], [IMP("HT"), "RCo.helper(x::Vector{HT}) = \"s\""], "RCo", "d(x::Vector{Int})::Int = e(x)")
c("boxmember", "RBox", [:RBox], "", "RBox", "d(x::Int)::Int = e(x)\nd(x::RBox.M)::Int = e(x)")
c("ambiguity", "RAmb", [:RAmb], "RAmb.am(x, y::Int) = 2", "RAmb", E)
c("splat", "RSpl", [:RSpl], "RSpl.am(x::Int, y) = \"s\"", "RSpl", E)
c("returntype", "RRt", [:RRt], "RRt.low(x::Int) = \"s\"", "RRt", E)
c("promoteop", "RPo, RPl", [:RPo], "Base.length(x::HT) = 1", "RPo, RPl", EH)
c("ownimage", "ROwn", [(:ROwn, [:Inner])], "", "ROwn", "d(x::Int)::Int = ROwn.Inner.e(x)")
for (n, P) in (("isa", "RIsa"), ("subtype", "RSubt"), ("applicable", "RAppB"))
    c("$(n)pkg", "RPl, $P, RAdd", [Symbol(P)], "", "$P, RPl", EH); c("$(n)pkgfirst", "RAdd, RPl, $P", [Symbol(P)], "", "$P, RPl", EH)
end
c("bakedisa", "RPl, RIsa, RBkI", [:RIsa, :RBkI], "", "RBkI, RPl", "d(x::HT)::Int = k(x)")
c("bakedapplicable", "RPl, RAppB, RBkA", [:RAppB, :RBkA], "", "RBkA, RPl", "d(x::HT)::Int = k(x)")
c("declnarrow", "RDc, RDcu", [:RDc, :RDcu], "@eval RDc @declare dec(x::Int)::String", "RDcu", E)
c("declmethod", "RDc, RDcu", [:RDc, :RDcu], "@eval RDc dec(x::Int) = \"s\"", "RDcu", E)
c("declwide", "RDc, RDcu", [:RDc, :RDcu], "@eval RDc @declare dec(x)::Union{Int,String}", "RDcu", E)
c("decllater", "RDc, RDcv", [:RDc, :RDcv], "@eval RDc @declare und(x::Int)::Union{Int,String}", "RDcv", E)
c("decllaterdep", "RDc, RDcv, RPl", [:RDc, :RDcv], "@declare RDc.und(x::Int)::Any", "RDcv", E)
c("none-RDcv", "RDc, RDcv", [:RDc, :RDcv], "", "RDcv", E)
c("applicableT", "RAppT", [:RAppT], "Base.delete_method(only(methods(RAppT.later)))", "RAppT", E)
c("hasmethodT", "RHasT", [:RHasT], "Base.delete_method(only(methods(RHasT.later)))", "RHasT", E)
c("invokeT", "RInvT", [:RInvT], "@eval RInvT h(x) = \"s\"", "RInvT", E)
c("getpropT", "RDep, RPropT", [:RDep, :RPropT], TAGS, "RPropT", E)
c("none-RAppT", "RAppT", [:RAppT], "", "RAppT", E)
c("none-RInvT", "RInvT", [:RInvT], "", "RInvT", E)
c("none-RPropT", "RDep, RPropT", [:RDep, :RPropT], "", "RPropT", E)
c("tworefused", "RTwo", [(:RTwo, [:A, :B])], "", "RTwo", "d(x::Int)::Int = RTwo.A.fa(x)")
c("tworefusedB", "RTwo", [(:RTwo, [:A, :B])], "", "RTwo", "d(x::Int)::Int = RTwo.B.fb(x)")
c("hiddenread", "RHid", [:RHid], "", "RHid", "d(x::Float64)::Int = RHid.hid(x)")
c("reviseentry", "RDep", [:RDep], "@eval RDep mid(x::Int) = 2x", "RDep", "d(x::Int)::Int = mid(x)")
c("revisedelete", "RDep", [:RDep], "Base.delete_method(only(methods(RDep.mid))); @eval RDep mid(x::Int) = 2x", "RDep", "d(x::Int)::Int = mid(x)")
c("mended", "RFor", [:RFor], ["RFor.classify(x::Int) = \"s\"", "RFor.classify(x::Int) = 3"], "RFor", E)
for (p, q) in (("RL", "RPl"), ("RM", "RPp"))
    chg = ["@eval $q const PT = \"s\"", "@eval $q.Sub const PT = \"s\"", "@eval $q const PT = \"s\"", "$q.later(x::H4) = 2",
           "@eval $q h5(x) = \"s\"", "@eval $q.Sub const PT = \"s\"", IMP("H7"), "$q.inner(x::H8) = \"s\""]
    for i in 1:8
        c("$p$i", "$p$i, $q", [Symbol(p, i)], chg[i], "$p$i, $q", "d(x::H$i)::Int = ln(x)")
        c("$(p)t$i", "$p$i, $q", [Symbol(p, i)], ["", chg[i]], "$p$i, $q", "d(x::H$i)::Int = ln(x)")
    end
end
# no change: a kept verdict should hold, nothing checked again
for (P, l) in ("RApp" => "", "RInv" => "", "RInvD" => ", RDep", "RIsa" => ", RPl", "RMem" => ", RPl", "RGetp" => ", RDep", "RImp" => ", RDep", "RImx" => ", RDep", "RGen" => ", RDep",
               "RGeo" => "", "RStr" => "", "RFor" => "", "RAmb" => "", "RSpl" => "", "RRt" => "", "RCt" => ", RDep", "RC3" => ", RC2b, RDep", "RCo" => "", "RL1" => ", RPl", "RM1" => ", RPp", "RL8" => ", RPl")
    b = P in ("RIsa", "RMem") ? EH : P == "RCo" ? "d(x::Vector{Int})::Int = e(x)" : startswith(P, r"R[LM]\d") ? "d(x::H$(P[3]))::Int = ln(x)" : E
    c("none-$P", P * l, P in ("RCt", "RC3") ? Symbol.(split("RDep " * (P == "RC3" ? "RC2b " : "") * P)) : [Symbol(P)], ["", ""], P * (occursin("RP", l) ? l : ""), b)
end
# the dependent checked by a task whose world is held at the one before the change
c("oldworld", "RFor", [:RFor], "RFor.classify(x::Int) = \"s\"", "RFor", E)
const CASE = ARGS[1]
if CASE == "list"
    println(join(sort!(collect(keys(C))), " "))
else
    load, roots, changes, uses, body = C[CASE]
    ev("using " * load)
    ans = nothing
    for s in changes
        w0 = Base.get_world_counter()
        isempty(s) || ev(s)
        global ans = CASE == "oldworld" ? Base.invoke_in_world(w0, down, uses, body) : Base.invokelatest(down, uses, body)
    end
    kept = join(["$(nameof(k)) $(v.passed ? "passed" : "refused")" for (k, v) in (NE8 ? B.KEPT : ())], ", ")
    n = NE8 ? B.RECHECKED[] : 0
    sure = all(v -> all(e -> e.sure, v.entries), NE8 ? values(B.KEPT) : ())
    held = [string(nameof(k)) => v for (k, v) in B.PASSED]
    fs = fresh([r isa Symbol ? g(r) : (g(r[1]), [Base.invokelatest(getglobal, g(r[1]), s) for s in r[2]]) for r in roots])
    f = Base.invokelatest(down, uses, body)
    wp = [k for (k, v) in held if v && any(((q, w),) -> string(nameof(q)) == k && !w, collect(B.PASSED))]
    flag = ans[1] && !f[1] ? "WRONG ACCEPTANCE" : !ans[1] && f[1] ? "stricter" : isempty(wp) ? "same" : "PASS HELD WRONGLY " * join(wp, " ")
    println("case ", rpad(CASE, 15), " | image ", ans[1] ? "ACCEPTED" : "REFUSED ", " (", n, " again; ", kept, sure ? "" : "; not sure", ") | fresh ", f[1] ? "ACCEPTED" : "REFUSED ", " | ", flag)
    ans[1] || println("    image: ", ans[2]); f[1] || println("    fresh: ", f[2]); foreach(x -> println("    fresh check: ", x), fs)
end
