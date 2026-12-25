# failed.jl: the "no" of a failed member check (finding 338). A family's member is checked at its first use; its operation is wrong or
# missing, the use raises; then a method makes it right. Each history in both orders (late: ask, define, ask; first: define, ask).
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
const HS = [ # name, the trait, what makes the member, before, the later definition
  ("a wrong result fixed",         "gsz(w::FX) = 1.5", "gsz(w::FX) = 3"),
  ("a wrong result, a method more specific", "gsz(w::FX) = 1.5", "gsz(w::FX{Int}) = 3"),
  ("a method missing, added",      "", "gsz(w::FX) = 3"),
  ("wrong below its body, fixed",  "below(x) = 1.5; gsz(w::FX) = below(w)", "below(x::FX) = 3"),
  ("missing below its body, added", "function below end; gsz(w::FX) = below(w)::Int", "below(x::FX) = 3"),
]
const TS = [("plain", "@trait Grow begin gsz(x::Grow)::Int end", "@implement Grow FX{P} where {P}", "Grow"),
            ("param", "@trait Grow{A} begin gsz(x::Grow)::Int end", "@implement Grow{P} FX{P} where {P}", "Grow"),
            ("param at its instance", "@trait Grow{A} begin gsz(x::Grow)::Int end", "@implement Grow{P} FX{P} where {P}", "Grow{Int}")]
const QS = [("box", "gsz(Dynamic{E}(FX(n)))"), ("at the set", "viaset(FX(n))"), ("in a vector", "(v = Vector{E}(undef, 1); v[1] = FX(n); gsz(v[1]))"), ("argument", "viaset(only(Any[FX(n)]))"), ("isa", "FX(n) isa E")]
wrongs = asked = 0
for (h, pre, def) in HS, (t, tr, imp, E) in TS
    r = Dict{Any,Any}()
    for order in (:late, :first)
        m = Module(); Core.eval(m, :(using TraitWorld)); ev(s) = Core.eval(m, Meta.parseall(s))
        try
            ev("struct FX{P}; x::P; end"); ev(tr); ev(pre); order == :first && ev(def); ev(imp); ev("viaset(x::$E) = gsz(x)")
            for (i, (q, b)) in enumerate(QS); ev("q$i(n) = $(replace(b, r"\bE\b" => E))"); end
            ask(i) = try repr(Base.invokelatest(getglobal(m, Symbol(:q, i)), 3)) catch e; string(nameof(typeof(e))) end
            if order == :late; r[:before] = [ask(i) for i in eachindex(QS)]; [ask(i) for i in eachindex(QS)]; ev(def); end
            r[order] = [ask(i) for i in eachindex(QS)]; r[(order, 2)] = [ask(i) for i in eachindex(QS)]
        catch e; r[order] = r[(order, 2)] = fill(first(replace(sprint(showerror, e), '\n' => ' '), 80), length(QS)) end
    end
    for (i, (q, _)) in enumerate(QS)
        global asked += 1; ok = r[:late][i] == r[:first][i] && r[(:late, 2)][i] == r[:first][i]; global wrongs += !ok
        println(rpad(h, 40), rpad(t, 22), rpad(q, 12), "before ", get(r, :before, fill("-", 9))[i], "; after ", r[:late][i], "; wanted ", r[:first][i], ok ? "" : "   WRONG")
    end
end
println("answers ", asked, ", wrong ", wrongs)
