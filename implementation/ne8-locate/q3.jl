# ne8-locate, question 3 (finding 363): what advances the world at a package's first check. As ../ne7-review/worlds.jl, with
# its steps (a) as written there, at top level, each result assigned to a new global of Main; (b) a control: the same
# assignments of plain values, no check; (c) the steps in one function, no global assigned; (d) in a process whose
# check came first in (c): what `_build_base` alone defines, and what it invalidates (Julia's own log of invalidations).
#     julia --project=<TraitWorld> q3.jl top|control|local|base|end|two
using TraitWorld
const TW = TraitWorld
const ARM = ARGS[1]
mod(name, body) = include_string(Main, "module $name\nusing TraitWorld\n@trait_module\n$body\nend\n")
mod(:P356, "export e1\np1(x::Int) = (x + \"one\"; 1)\ne1(x::Int)::Int = p1(x)")
mod(:Q356, "using ..P356\nexport q1\nq1(x::Int)::Int = P356.p1(1)")
w() = Int(Base.get_world_counter())
verdict(r) = join((string(v.method.name, ":", v.verdict) for v in r.verdicts), ",")
if ARM == "top"
    TW._build_base(); println("start (after _build_base) ", w())
    es = TW.package_entries(Main.P356);       println("es = package_entries: ", w())
    cs = TW.check_signature(es[1]);           println("cs = check_signature: ", w())
    s2 = TW._served_check_signature(es[1], cs); println("s2 = _served_check_signature: ", w())
    r = check_bounds(Main.P356);              println("r = check_bounds: ", w())
    r = check_bounds(Main.P356);              println("r = check_bounds again: ", w())
elseif ARM == "control"
    println("start ", w())
    g1 = 1; println("g1 = 1: ", w())
    g2 = 2; println("g2 = 2: ", w())
    g3 = "x"; println("g3 = \"x\": ", w())
    g3 = "y"; println("g3 = \"y\" again: ", w())
elseif ARM == "local"
    function steps(M, N)
        println("start ", w())
        TW._build_base(); println("_build_base: ", w())
        es = TW.package_entries(M); println("package_entries: ", w())
        cs = TW.check_signature(es[1]); println("check_signature: ", w())
        TW._served_check_signature(es[1], cs); println("_served_check_signature: ", w())
        r = check_bounds(M); println("check_bounds(P356): ", w(), "  ", verdict(r))
        r = check_bounds(N); println("check_bounds(Q356): ", w(), "  ", verdict(r))
    end
    steps(Main.P356, Main.Q356)
elseif ARM == "two"      # finding 356's order: Q's check, then P's, in one world
    function two(M, N)
        TW._build_base()
        w0 = w()
        rq = check_bounds(N); w1 = w(); rp = check_bounds(M)
        println("w0 ", w0, ", after Q's check ", w1, ", after P's ", w(), ": Q ", verdict(rq), "; P ", verdict(rp))
        for v in rp.verdicts, f in v.faults; println("  P: ", f.kind, ": ", first(string(f.what), 160)); end
    end
    two(Main.P356, Main.Q356)
elseif ARM == "base"
    function base()
        tables() = Set{Method}(m for m in Base.MethodList(Core.methodtable).ms)
        m0 = tables(); w0 = w()
        log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
        TW._build_base()
        ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
        w1 = w()
        println("_build_base: the world ", w0, " to ", w1, " (", w1 - w0, ")")
        new = setdiff(tables(), m0)
        println("methods added to Julia's own method table: ", length(new)); for m in new; println("  ", m.module, ".", m.name, " ", m.sig, " ", m.file, ":", m.line); end
        println("methods in the build's overlay table: ", length(Base.MethodList(getfield(TW, :_BUILD_BASE)).ms))
        for m in Base.MethodList(getfield(TW, :_BUILD_BASE)).ms; println("  overlay: ", m.module, ".", m.name, " world ", m.primary_world); end
        println("Julia's log of invalidations: ", length(log), " entries"); foreach(x -> println("  ", first(repr(x), 200)), log[1:min(end, 40)])
        println("files: ", TW._BUILD_BASE_STATE.files, "; replaced ", length(TW._BUILD_BASE_STATE.replaced), ", left out ", length(TW._BUILD_BASE_STATE.left_out))
    end
    base()
elseif ARM == "end"      # a module's end in the mode of its own: the world before and after, against the same module in no mode
    function ends()
        TW._build_base()
        for (n, mode) in (("Z1", ""), ("Z2", "@enforce_fully_typed"), ("Z3", ""), ("Z4", "@enforce_fully_typed"))
            w0 = w()
            log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
            Core.eval(Main, Meta.parse("module $n\nusing TraitWorld\n$(mode == "" ? "@trait_module" : "")\n$(mode == "" ? "" : mode * " @trait_module")\nexport f\nf(x::Int)::Int = x + 1\nend"))
            ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
            M = Base.invokelatest(getglobal, Main, Symbol(n))
            println(n, " ", mode, ": ", w() - w0, " worlds; names ", setdiff(names(M; all = true), [:f, Symbol(n), Symbol("#f"), :eval, :include]), "; log ", length(log))
        end
    end
    ends()
end
exit(0)
