# chk1-review: small packages: what the check says, what a run at members does.
#     julia --project=<TraitWorld> harness.jl <cases file> <i>/<n> [regex]       (run.sh; shard i of n)
# c(name, want, body, calls; dep, plain, kind): `want` :refuse | :pass | :any. The module exports what the body exports; `dep`: a fully typed
# package it uses (module D); `plain`: a plain one (module P); `after`: code run after the module's end. `calls` run each in the module.
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
const C = Any[]
# (a short definition with a declared result and a `where` is written long, as Julia reads it so)
long(l) = (m = match(r"^((?:@inline )?[\w.!]+\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
c(n, want, body, calls...; dep = "", plain = "", after = "", mode = "@enforce_fully_typed", kind = first(split(n, ':'))) = push!(C, (; n, want, body, calls, dep, plain, after, mode, kind))
include(joinpath(@__DIR__, ARGS[1]))
const I, N = parse.(Int, split(ARGS[2], '/'))
const RX = length(ARGS) > 2 ? Regex(ARGS[3]) : r""
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
short(x, n = 420) = first(replace(string(x), r"\s+" => " ", r"TraitWorld\.StandIns\.Opaque_(\d+)_under_([A-Za-z]{1,10})[A-Za-z0-9]*" => s"S\1_\2", r"TraitWorld\.Opaque\{(\d+)\}" => s"S\1"), n)
const BAD = Any[MethodError, TypeError, UndefVarError, FieldError, CanonicalIndexError, TW.NotFullyTypedError]
isdefined(TW, :AssumptionError) && push!(BAD, TW.AssumptionError)
# AHEAD=1: does the called entry build whole at the call's own types?
function ahead(M, x)
    ex = Meta.parse(x)
    Meta.isexpr(ex, :call) && all(a -> !Meta.isexpr(a, :parameters) && !Meta.isexpr(a, :kw), ex.args) || return "BUILD not asked"
    return try
        vals = Base.invokelatest(() -> Any[Core.eval(M, a) for a in ex.args])
        a = Base.invokelatest(B.ask_build, Tuple{map(Core.Typeof, vals)...}, Base.get_world_counter(), TW._build_base())
        string("BUILD ", a.state, a.state === :builds ? "" : " " * short(a.why, 200))
    catch e; "BUILD raises " * short(sprint(showerror, unwrap(e)), 100) end
end
for (k, q) in enumerate(C)
    (k % N == I % N && occursin(RX, q.n)) || continue
    M = "X$k"; t0 = time(); rests = ""; rep = nothing
    verdict, msg = try
        quiet() do
            isempty(q.plain) || include_string(Main, "module P$k\n$(q.plain)\nend")
            isempty(q.dep) || include_stated(Main, "module D$k\nusing TraitWorld\n$(q.mode) @trait_module\n$(longs(q.dep))\nend")
            include_stated(Main, "module $M\nusing TraitWorld\n$(isempty(q.dep) ? "" : "using ..D$k; const D = D$k")\n$(isempty(q.plain) ? "" : "using ..P$k; const P = P$k")\n@enforce_fully_typed @trait_module\n$(longs(q.body))\nend")
            isempty(q.after) || include_string(Main, replace(q.after, "X." => "$M."))
        end
        "pass", ""
    catch e
        e = unwrap(e)
        (e isa TW.PackageCheckError ? "refused" : "ERROR"), short(join(split(sprint(showerror, e), '\n')[(e isa TW.PackageCheckError ? 2 : 1):end], " / "))
    end
    dt = time() - t0
    runs = String[]; bad = false
    if verdict == "pass"
        rep = Base.invokelatest(check_bounds, getglobal(Main, Symbol(M)))
        rests = short(join(unique(string(f.what) for v in rep.verdicts for f in v.residuals), " | "), 700)
        B.passes(rep) || (verdict = "pass/later " * string(first(v for v in rep.verdicts if v.verdict !== :pass).verdict))
        for x in q.calls
            r = try Base.invokelatest(include_string, getglobal(Main, Symbol(M)), x); "returns" catch e
                e = unwrap(e); any(T -> e isa T, BAD) && (bad = true); short(string("raises ", nameof(typeof(e)), " ", sprint(showerror, e)), 130) end
            push!(runs, x * " → " * r)
            get(ENV, "AHEAD", "") == "1" && push!(runs, ahead(getglobal(Main, Symbol(M)), x))
        end
        if get(ENV, "AHEAD", "") == "1"
            a = try Base.invokelatest(builds_ahead, getglobal(Main, Symbol(M))) catch e; push!(runs, "builds_ahead raises " * short(sprint(showerror, unwrap(e)), 100)); nothing end
            a === nothing || push!(runs, "AHEAD " * join((string(e.state, e.state === :fails ? short(string(" ", Base.invokelatest(B.ahead_reason, e)), 200) : "") for e in a.entries), ", "))
        end
    end
    s = verdict == "ERROR" ? "ERROR" : bad ? (q.want === :pass ? "RIGHT RAISES" : "WRONG ACCEPTANCE") :
        verdict == "pass" ? (q.want === :refuse ? "passes, no raise" : "ok") : q.want === :pass ? "false refusal" : "ok"
    println(join((q.n, q.want, verdict, s, string(round(dt; digits = 1)), msg, join(runs, " ; "), rests), '\t')); flush(stdout)
end
