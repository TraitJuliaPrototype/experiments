# rand.jl <seed> <callers> <events>: a random program (gen.jl) in one session. The callers are asked in a random order, some twice, so that a caller compiled later finds the instances an earlier one left.
# After each event every caller compiled before is asked again, and its answer compared with the same caller defined now. STALE: they differ and one of them is an answer. At some events, and at the end, the
# program as it is now is defined in a module of its own and asked there too (COPY: the caller defined now differs from it, so what both share is stale).
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error); include("gen.jl")
# A method is deleted in the newest world (`invokelatest`): from an older one the deletion leaves code valid, a finding of its own (1011, probes/tie_deleted.jl).
seed, nc, ne = parse.(Int, ARGS); const g = Gen(Xoshiro(seed), 0)
newmod(n) = (m = Module(n); Core.eval(m, :(using TraitWorld)); Core.eval(m, Meta.parseall(BASE)); m); ev(m, s) = Core.eval(m, Meta.parseall(s)); const M = newmod(:P)
const ms = Pair{String,Any}[]; const replaced = Pair{String,Any}[]; const mems = String[]; const hist = String[]; stale = copies = asked = 0; const FIRST = Dict{String,Int}()
opf(m, s) = Base.invokelatest(getglobal, m, Symbol(opof(s)))
function addmethod(s)
    try ev(M, s) catch e; return false; end
    m = argmax(x -> x.primary_world, collect(Base.invokelatest(methods, opf(M, s)))); append!(replaced, filter(p -> p[2].sig == m.sig, ms)); filter!(p -> p[2].sig != m.sig, ms); push!(ms, s => m); true
end
# (a method deleted brings back the one it had replaced, as in plain Julia)
revive(m) = (i = findlast(p -> p[2].sig == m.sig, replaced); i === nothing || (push!(ms, replaced[i]); deleteat!(replaced, i)))
addmem(s) = !(s in mems) && try ev(M, "@implement $s"); push!(mems, s); true catch; false end
for s in general(g); addmethod(s) || println("NOT DEFINED ", s); end
for f in FAMS; addmem("Grow $(fam(f))") || println("NOT DECLARED ", f); end
for _ in 1:pick(g, 0:3); chance(g, 0.5) ? addmethod(newmethod(g)) : addmem(pick(g, MEMS)); end
const cs = [caller(g) for _ in 1:nc]; const live = collect(1:nc)       # live[i]: the suffix of the caller asked for cs[i]
for (i, c) in enumerate(cs); ev(M, define(c, i)); end
for i in shuffle(g.rng, 1:nc); chance(g, 0.85) && (ask(M, Symbol("c$i")); chance(g, 0.3) && ask(M, Symbol("c$i"))); end
show_(what, c, a, b) = (println(what, " seed $seed after `", hist[end], "`: ", c.form, " ", c.op, " ", c.v, " ", c.w, " ", c.y, ": ", a, " for ", b); length(hist) > 1 && println("    before it: ", join(hist[1:end-1], " ; ")))
answer(x) = !(x isa Symbol)
const ERRS = Dict{Any,Int}(); const KIND = Dict{String,Int}(); kindof(h) = startswith(h, "again") ? "replaced" : startswith(h, "delete") ? "deleted" : startswith(h, "@impl") ? "declared" : startswith(h, "take") ? "taken-back" : "defined"
n = nc
for e in 1:ne
    r = rand(g.rng); what = ""
    if r < 0.45; s = newmethod(g); addmethod(s) && (what = s)
    elseif r < 0.6; p = pick(g, ms); s = string(head(p[1]), " = ", body(g, opof(p[1]))); addmethod(s) && (what = "again: $s")
    elseif r < 0.72; q = [p for p in ms if occursin(r"\{|All|Sub|Union|::Int\)", head(p[1]))]; isempty(q) || (p = pick(g, q); Base.invokelatest(Base.delete_method, p[2]); filter!(x -> x !== p, ms); revive(p[2]); what = "delete $(head(p[1]))")
    elseif r < 0.9; s = pick(g, MEMS); addmem(s) && (what = "@implement $s")
    else q = filter(x -> !startswith(x, "Grow"), mems); isempty(q) || (s = pick(g, q); i = findfirst(' ', s); try ev(M, "delete_membership($(s[1:i-1]), $(s[i+1:end]))"); filter!(!=(s), mems); what = "take back $s" catch; end); end
    what == "" && continue; push!(hist, what); full = chance(g, 0.2) || e == ne; N = nothing
    if full
        N = newmod(:N); for (s, _) in ms; ev(N, s); end; for s in mems; try ev(N, "@implement $s") catch; end; end
    end
    for (i, c) in enumerate(cs)
        a = ask(M, Symbol("c$(live[i])")); global n += 1; ev(M, define(c, n)); b = ask(M, Symbol("c$n")); global asked += 1
        if !isequal(a, b)
            if answer(a) || answer(b); global stale += 1; FIRST[c.form] = get(FIRST, c.form, 0) + 1; ev_ = kindof(hist[end]); KIND[ev_] = get(KIND, ev_, 0) + 1; show_("STALE", c, a, b); else; ERRS[(a, b)] = get(ERRS, (a, b), 0) + 1; end
        end
        (!isequal(a, b) || chance(g, 0.15)) && (live[i] = n)
        if full; ev(N, define(c, i)); d = ask(N, Symbol("c$i")); global copies += 1; isequal(b, d) || (answer(b) || answer(d) ? (global stale += 1; show_("COPY", c, b, d)) : (ERRS[(:copy, b, d)] = get(ERRS, (:copy, b, d), 0) + 1)); end
    end
end
println("seed $seed callers $nc events $(length(hist)) asked $asked copies $copies stale $stale; forms ", join(["$k $v" for (k, v) in sort!(collect(FIRST))], " "), "; events ", join(["$k $v" for (k, v) in sort!(collect(KIND))], " "), "; other errors ", join(["$k $v" for (k, v) in ERRS], ", "))
