# In a session of serve.sh: functions of the library read again from the stage's sources, and the check asked of single entries.
using TraitWorld, TraitDifferentialEquations
const TW = TraitWorld; const B = TW.Bounds; const O = TraitDifferentialEquations.ODECore
const SRC = "/p/projects/coen/julia-trait-bound/wt/ode-tw/src"
function defname(x)
    x isa Expr || return nothing
    x.head in (:function, :(=), :where, :(::), :call, :macrocall) || return nothing
    x.head === :macrocall && return defname(x.args[end])
    x.head === :call && return x.args[1] isa Symbol ? x.args[1] : x.args[1] isa Expr && x.args[1].head === :. ? x.args[1].args[2].value : nothing
    x.head === :(=) && x.args[1] isa Symbol && return nothing
    return defname(x.args[1])
end
function reload(M, file, names...)
    n = 0
    function go(x)
        x isa Expr || return
        x.head in (:toplevel, :block, :module) && return foreach(go, x.args)
        defname(x) in names && (Core.eval(M, x); n += 1)
    end
    go(Meta.parseall(read(joinpath(SRC, file), String); filename = file))
    println("read again: ", join(names, ", "), " (", n, " methods)")
end
function show_verdicts(r; n = 12, L = 600, all = false)
    for v in r.verdicts
        all || v.verdict !== :pass || (println("== ", v.method.name, ":", v.method.line, " pass  returns ", first(string(v.rt), 200)); continue)
        println("== ", v.method.name, ":", v.method.line, " ", v.verdict, " ", first(string(v.sig), 500), "\n   returns ", first(string(v.rt), 300))
        for f in first(unique(f -> (f.kind, string(f.what), f.line), v.faults), n); println("   - ", basename(string(f.file)), ":", f.line, " ", f.kind, ": ", first(string(f.what), L)); end
    end
end
"The entries of ODECore at a line (or lines) of core.jl (`file`), checked."
function ask(lines...; file = "core.jl", kw = true, M = O, o...)
    ms = Method[m for m in Base.invokelatest(B.bounds_entries, M) if m.line in lines && endswith(string(m.file), file) && (kw || !B.is_kwcall(m))]
    show_verdicts(Base.invokelatest(B.check_bounds, M; ms); o...)
end
"A module's text, checked in the session."
function mod(text; o...)
    M = Core.eval(Main, Meta.parse("module X$(time_ns())\nusing TraitWorld\n@trait_module\n$text\nend"))
    show_verdicts(Base.invokelatest(B.check_bounds, M); o...)
    return M
end
