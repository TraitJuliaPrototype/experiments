# pkgload.jl <package> : load it (it is compiled first) and say what comes.
p = Symbol(ARGS[1])
try Core.eval(Main, :(import $p)); println("LOADED ", p) catch e; println("ERROR AT LOAD ", first(sprint(showerror, e), 600)) end
if isdefined(Main, p); M = getglobal(Main, p); W = Base.invokelatest(getglobal, M, :W)
    for (f, x, y) in ((max, -0.0, 0.0), (hypot, 1.0, 1e-9)); a, b = Base.invokelatest(W, x), Base.invokelatest(W, y); m = Base.invokelatest(which, f, typeof.((a, b))); println(f, "(", x, ", ", y, ") = ", Base.invokelatest(f, a, b), "   by ", m.file, ":", m.line, " of ", m.module); end
end
