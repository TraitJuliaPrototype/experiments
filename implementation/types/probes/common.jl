# Helpers of the probes: each line of a probe prints its label and the value, or the error's first line.
const HAS_TW = !haskey(ENV, "PLAIN")
if HAS_TW
    using TraitWorld
    const TW = TraitWorld
end
function errline(e)
    while e isa LoadError; e = e.error; end
    s = sprint(showerror, e)
    string(nameof(typeof(e)), ": ", first(replace(s, "\n" => " | "), 420))
end
"`tr(label) do … end`: prints the label and the result, or the error"
function tr(f, label)
    print(rpad(label, 46)); flush(stdout)
    r = try
        v = Base.invokelatest(f)
        repr(v)
    catch e
        "RAISES " * errline(e)
    end
    println(" => ", r); flush(stdout)
end
"evaluates a module expression at the top level; prints how it ended"
function mod(label, ex)
    while Meta.isexpr(ex, :block)
        ex = only(filter(a -> !(a isa LineNumberNode), ex.args))
    end
    t = @elapsed r = try
        Core.eval(Main, ex); "ENDED, no refusal"
    catch e
        "REFUSED " * errline(e)
    end
    println(rpad(label, 46), " => ", r, "   (", round(t; digits = 1), " s)"); flush(stdout)
end
"the bounds check's verdict per entry of a module"
function verdicts(M)
    r = Base.invokelatest(TW.Bounds.check_bounds, M)
    for v in r.verdicts
        println("   ", rpad(string(v.method.name, " @", v.method.line), 22), " ", v.verdict, "  rt=", v.rt)
        for f in v.faults;    println("        fault    ", f.kind, ": ", first(string(f.what), 330)); end
        for f in v.residuals; println("        residual ", f.kind, ": ", first(string(f.what), 200)); end
    end
    r
end
