# w352b-review (E-787), two tasks: code a check infers while a FAILED member is asked again. E is used before its
# `@implement` (fails), declared, and its last operation is wrong (1.5 for Int), after N operations whose inference takes a
# while: the next use checks it really and fails. Meanwhile the main task makes its first call of `g_k`, which the check has
# inferred and which uses E at a set. Rule: g_k raises. `asked.jl <again|first> <N> <wait ms>`; first: no use before.
# `asked.jl <…> <N> <wait ms> valid`: every operation is right, so the check must pass, whatever the other task compiles.
using TraitWorld
const N = parse(Int, ARGS[2]); const again = ARGS[1] == "again"; const W = parse(Float64, ARGS[3]); const VALID = length(ARGS) > 3
sh(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 90) end
ops = [Symbol(:op, i) for i in 1:N]
Core.eval(Main, :(@trait Early begin; aop(x::Early)::Int; $([:($o(x::Early)::Int) for o in ops]...); zop(x::Early)::Int; end))
@noinline help(x::Early) = 7
h(x, ::Val{0}) = 1
h(x, ::Val{n}) where {n} = (s = 0; for y in (x, (x, n), Val(n)); s += length(string(typeof(y))); end; s % 7 + h((x,), Val(n - 1)))
bad = 0; hit = 0; out = String[]
for k in 1:8
    E = Symbol(:E, k); g = Symbol(:g, k); ga = Symbol(:ga, k); v = Symbol(:v, k)
    Core.eval(Main, quote
        struct $E{P} <: Early; x::P; end
        @noinline $g(e) = help(e)
        @noinline $ga(e) = $g(e) + 1
        aop(e::$E) = $ga(e)
        $([:($o(e::$E) = h(($k, $i), Val(6))::Int) for (i, o) in enumerate(ops)]...)
        zop(e::$E) = $(VALID ? 1 : 1.5)
        @noinline $v(x::Early) = 0
    end)
    x = Base.invokelatest(getglobal(Main, E), 1); G = getglobal(Main, g); GA = getglobal(Main, ga); V = getglobal(Main, v)
    b = again ? sh(() -> Base.invokelatest(V, x)) : "-"
    Core.eval(Main, :(@implement Early $E{P} where {P}))
    t0 = time_ns(); t = Threads.@spawn sh(() -> Base.invokelatest(V, x))
    r = Any[nothing, nothing]
    while time_ns() - t0 < W * 1e6; GC.safepoint(); end
    t1 = time_ns()
    try; r[1] = Base.invokelatest(G, x); catch e; r[1] = e; end
    d1 = istaskdone(t); t2 = time_ns()
    try; r[2] = Base.invokelatest(GA, x); catch e; r[2] = e; end
    d2 = istaskdone(t); c = fetch(t); t3 = time_ns()
    final = sh(() -> Base.invokelatest(V, x))
    w = VALID ? final != "0" : any(y -> !(y isa Exception), r); global bad += w; global hit += !d1
    push!(out, string(k, ": before ", first(b, 16), "; g ", r[1] isa Exception ? "raised" : r[1], " in ", (t2 - t1) ÷ 10^6, " ms (check over: ", d1, "), ga ", r[2] isa Exception ? "raised" : r[2], " (", d2, "); check ", first(c, 100), " after ", (t3 - t0) ÷ 10^6, " ms; later g ", first(sh(() -> Base.invokelatest(G, x)), 8)))
end
println("asked: ", join(ARGS, " "), ": wrong ", bad, " of 8; the call ended before the check ", hit); foreach(s -> println("asked:   ", s), out[[1, 2, 5, 8]])
