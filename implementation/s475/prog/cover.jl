# s475 (E-888), from m368's cover.jl: one row of rows.jl in this process. `cover.jl <row> session|image [guards]`
# A function's warm calls, the event, then its last calls, made by a compiled caller that dispatches at run time (dyn), by
# a caller compiled at the arguments' types (stat), and at top level (top): eight functions, `b` with the last calls made
# before the event too. Each against the method the rules name and against a function that was never called (cold).
using TraitWorld, MD
include(joinpath(@__DIR__, "rows.jl"))
const NAME, WAY = ARGS[1], ARGS[2]; const r = Dict(ROWS)[NAME]
ev(s) = Core.eval(Main, Meta.parseall(s))
if WAY == "image"
    P = Symbol("PR_", replace(NAME, "-" => "_")); Core.eval(Main, :(using $P))
else
    foreach(F -> foreach(ev, defs(r, F)), FW)
end
fn(s) = Base.invokelatest(getglobal, Main, Symbol(s))
args(s) = Base.invokelatest(eval, Meta.parse(s))::Tuple
out(f) = try f() catch e; e isa MethodError ? (Base.invokelatest(applicable, e.f, e.args...) ? :M : :A) : nameof(typeof(e)) end
function one(F, a)
    startswith(F, "dyn") ? out(() -> Base.invokelatest(fn(F * "_D"), Any[a...])) :
    # (a caller compiled at the wide types of `at`, where the value is one of them; else as `stat`)
    startswith(F, "wide") && Base.invokelatest(fn(F * "_I"), a...) ? out(() -> Base.invokelatest(fn(F * "_W"), Base.invokelatest(fn(F * "_R"), a...)...)) :
    startswith(F, "stat") || startswith(F, "wide") ? out(() -> Base.invokelatest(fn(F * "_S"), a...)) :
    out(() -> Core.eval(Main, isempty(r.call) ? Expr(:call, Symbol(F), map(QuoteNode, a)...) : Expr(:call, Symbol(F), Expr(:parameters, Expr(:kw, :k, 1)), map(QuoteNode, a)...)))
end
for F in FW
    foreach(w -> one(F, args(w)), r.warm)
    endswith(F, "b") && foreach(p -> one(F, args(p[1])), r.fin)
end
if !isempty(r.ev)
    occursin(r"\bF\b", r.ev) || ev(r.ev)
    if occursin(r"\bF\b", r.ev)       # the method in each function, then the rest once
        ps = split(r.ev, "; ")
        foreach(F -> ev(replace(ps[1], r"\bF\b" => WAY == "image" ? "$(nameof(parentmodule(fn(F)))).$F" : F)), FW)
        foreach(ev, ps[2:end])
    end
end
late = isempty(r.ev) || !occursin(r"\bF\b", r.ev) ? String[] : [split(r.ev, "; ")[1]]
want = [p[2] for p in r.fin]; bad = String[]
cold = map(enumerate(r.fin)) do (i, p)
    F = "cold$i"; foreach(ev, defs((; r..., m = [r.m; late]), F))
    out(() -> Base.invokelatest(fn(F * "_D"), Any[args(p[1])...]))
end
strip_(m) = replace(string(m.sig), r"typeof\([^)]*\)" => "f", r"#\w+#\d+" => "f")
for F in FW
    got = [[one(F, args(p[1])) for p in r.fin] for _ in 1:2]
    got == [want, want] || push!(bad, "$F " * join(got[1], " ") * (got[1] == got[2] ? "" : " then " * join(got[2], " ")))
end
# reflection, on the warm functions and a cold one: the method `which` names, `hasmethod`, and how many `methods` lists
refl = String[]
for (i, p) in enumerate(r.fin), F in FW
    isempty(r.call) || continue
    T = Tuple{map(Core.Typeof, args(p[1]))...}; f, c = fn(F), fn("cold$i")
    ask(g) = (out(() -> strip_(Base.invokelatest(which, g, T))), out(() -> Base.invokelatest(hasmethod, g, T)), out(() -> length(Base.invokelatest(methods, g, T))))
    ask(f) == ask(c) || push!(refl, "$F $(p[1]): $(ask(f)) cold $(ask(c))")
end
flush(stderr); println("cover: ", rpad(NAME, 13), rpad(WAY, 8), "want ", join(want, " "), cold == want ? "" : " COLD " * join(cold, " "),
        isempty(bad) ? "  ok" : "  WRONG: " * join(bad, "; "), isempty(refl) ? "" : "  REFLECTION: " * join(refl, "; "))
if "guards" in ARGS
    walk(g, x) = x isa Core.TypeMapEntry ? (while x isa Core.TypeMapEntry; g(x); x = x.next; end) :
        x isa Core.TypeMapLevel ? foreach(k -> isdefined(x, k) && walk(g, getfield(x, k)), fieldnames(Core.TypeMapLevel)) :
        x isa GenericMemory ? foreach(i -> isassigned(x, i) && walk(g, x[i]), 1:length(x)) : nothing
    walk(Core.methodtable.cache.cache) do e
        e.func isa Core.MethodInstance && e.sig isa DataType && e.sig.parameters[1] === typeof(fn("dyna")) && println("    entry ", e.sig, " worlds ", e.max_world == typemax(UInt) ? "open" : "ended", " guards ", collect(e.guardsigs))
    end
end
