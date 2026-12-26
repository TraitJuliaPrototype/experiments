# randimg.jl <seed> <callers> <order>: the packages of genimg.jl loaded in the order given (as `A,U,L1,L2,V`), then six events in the session (a method defined, replaced or deleted, a membership declared or taken
# back). After each, every caller of a loaded package is asked, and its answer compared with the same caller defined in the session now.
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error); include("gen.jl")
seed, nc = parse.(Int, ARGS[1:2]); order = split(ARGS[3], ","); const g = Gen(Xoshiro(seed + 100000), 0); mod(n) = Symbol("Re$seed$n"); const PK = ("A", "U", "V")
# (the same draws as genimg.jl, up to the callers)
include("draws.jl"); const cs = draws(g, nc, parse(Int, ENV["EVENTS"]))
stale = asked = n = 0; done = String[]; hist = String[]; dead = Set{Any}(); const T = Module(:T); Core.eval(T, :(using TraitWorld)); ev(s) = Core.eval(T, Meta.parseall(s))
function check(what)
    push!(hist, what)
    for (p, l) in zip(PK, cs), (i, c) in enumerate(l)
        (p in done && !((p, i) in dead)) || continue; Q = Base.invokelatest(getglobal, Main, mod(p)); a = ask(Q, Symbol("c$(lowercase(p))$i"))
        global n += 1; ev(define(c, n)); b = ask(T, Symbol("c$n")); global asked += 1; isequal(a, b) && continue
        (a isa Symbol && b isa Symbol) && continue
        global stale += 1; push!(dead, (p, i)); println("STALE seed $seed order ", ARGS[3], " after `$what`: $p's ", c.form, " ", c.op, " ", c.v, " ", c.w, " ", c.y, ": ", a, " for ", b, length(hist) > length(order) ? "; before it: " * join(hist[length(order)+1:end-1], " ; ") : "")
    end
end
for q in order
    Core.eval(Main, Meta.parse("using $(mod(q))")); push!(done, q); q == "A" && ev("import $(mod("A")): $EXPORTS"); check("using $q")
end
own() = [m for f in (:op1, :op2, :op3, :op4) for m in Base.invokelatest(methods, Base.invokelatest(getglobal, T, f)) if nameof(m.module) in (mod("L1"), mod("L2"), :T)]
g2 = Gen(Xoshiro(seed + 7 * length(done[2]) + sum(Int, ARGS[3])), 5000)
for e in 1:6
    r = rand(g2.rng); what = ""
    if r < 0.45; s = newmethod(g2); try ev(s); what = s catch; end
    elseif r < 0.65; o = own(); isempty(o) || (m = pick(g2, o); Base.invokelatest(Base.delete_method, m); what = "delete $(m.sig)")
    elseif r < 0.85; s = pick(g2, MEMS); try ev("@implement $s"); what = "@implement $s" catch; end
    else; s = pick(g2, MEMS); i = findfirst(' ', s); try ev("delete_membership($(s[1:i-1]), $(s[i+1:end]))"); what = "take back $s" catch; end; end
    what == "" || check(what)
end
println("seed $seed order $(ARGS[3]) asked $asked events $(length(hist)) stale $stale")
