# undone.jl <signature>: the edit made, checked and taken back; then where the way to what is still refused leaves what a check from nothing reaches
const SIG = ARGS[1]; empty!(ARGS); push!(ARGS, "debug"); include(joinpath(@__DIR__, "random.jl"))
mi_of(S) = (m = Base._which(S); CC.specialize_method(m.method, m.spec_types, m.sparams))
who(ci) = ci.owner === TW._BUILD_BASE ? "kept" : ci.owner isa CC.ClosedCheck ? "own" : string(ci.owner)
function reach()
    k = only(c for c in values(TW._CHECKS_KEPT) if c isa CC.ClosedCheck); w = Base.get_world_counter(); m = Base._which(M); mi = CC.specialize_method(m.method, m.spec_types, m.sparams)
    by = Base.IdDict{Any,Any}(mi => nothing); q = Any[mi]; codes = Base.IdDict{Any,Any}()
    while !isempty(q)
        x = popfirst!(q); codes[x] = cs = TW._check_codes(k, x, w)
        for c in cs, e in c.edges; how = e isa Core.CodeInstance ? "code" : "instance"; e isa Core.CodeInstance && (e = CC.get_ci_mi(e)); e isa Core.MethodInstance && !haskey(by, e) && (by[e] = (x, how); push!(q, e)); end
    end
    return by, codes
end
r0 = ask(M)[1]; by0, c0 = reach()
born = Base.get_world_counter()
mi = mi_of(Core.eval(Main, Meta.parse(SIG))); old = Set(methods_of(mi)); w = Base.get_world_counter(); Core.eval(Main, edit(mi))
kept0 = Set{Any}(objectid(c) for cs in values(c0) for c in cs)
Base.invoke_in_world(w, ask, M); new = only(m for m in Base.invokelatest(methods_of, mi) if !(m in old)); Base.delete_method(new)
r = ask(M)[1]; by, cs = reach()
let x = split(text(r0), '\n'), y = split(text(r), '\n'); foreach(l -> l in y || println("before | ", l), x); foreach(l -> l in x || println("now    | ", l), y); end
println("accepted ", isfullytyped(r), ", sites ", length(r.sites))
out = [x for x in keys(by) if !haskey(by0, x)]; println("reached now and not before: ", length(out))
shown = 0
for x in out
    y, how = by[x]; haskey(by0, y) || continue
    global shown += 1; shown > 12 && break
    println("\n", first(string(y), 220), "\n    -> [", how, "] ", first(string(x), 220))
    for (n, set) in (("before", c0), ("now", cs)), c in get(set, y, []); println("       ", n, " ", who(c), " ", c.min_world, ":", c.max_world, " result ", first(string(c.rettype), 60), " effects ", c.ipo_purity_bits, " edges ", length(c.edges), n == "now" ? (objectid(c) in kept0 ? " the same code" : " made since") : ""); end
    for c in get(cs, x, []); println("       callee now ", who(c), " ", c.min_world, ":", c.max_world, " result ", first(string(c.rettype), 60)); end
end
println("\n== codes whose answer changed")
ans(c) = (c.rettype, c.exctype, c.ipo_purity_bits, isdefined(c, :rettype_const) ? c.rettype_const : nothing)
let n = 0
    for (x, a) in c0
        b = get(cs, x, nothing); (b === nothing || isempty(a) || isempty(b)) && continue
        p, q = last(a), last(b); p === q && continue
        same = ans(p)[1] == ans(q)[1] && ans(p)[3] == ans(q)[3]
        (n += 1) > 60 && break
        println(same ? "  " : "! ", who(p), "->", who(q), " ", first(string(x), 170), " | ", first(string(p.rettype), 40), " -> ", first(string(q.rettype), 40), " ", p.ipo_purity_bits, " -> ", q.ipo_purity_bits, " edges ", length(p.edges), " ", length(q.edges), " codes ", length(a), " ", length(b))
    end
end
println("\n== refused in"); for s in r.sites; println(first(string(s.code), 200), " ", s.file, ":", s.line); end
println("\n== the refused code; the method is ", new.primary_world, ", taken back; now ", Base.get_world_counter())
for x in unique(s.code for s in r.sites)
    ci = x.cache
    while true
        println(who(ci), " ", ci.min_world, ":", ci.max_world, " ", x, " names the edit: ", any(e -> (e isa Core.CodeInstance ? CC.get_ci_mi(e) : e) isa Core.MethodInstance && (e isa Core.CodeInstance ? CC.get_ci_mi(e) : e).def === new, ci.edges), "; ", [e isa Core.CodeInstance ? CC.get_ci_mi(e) : e for e in ci.edges if occursin(">>", string(e))])
        isdefined(ci, :next) || break; ci = ci.next
    end
end
println(Base.which(>>, (UInt64, UInt8))); println(Base.code_typed(>>, (UInt64, UInt8))[1][2])
