# project: TraitWorld
# Gate n178 (findings 435, 436; compiler §10.4): what a member's check notes is answered before the check ends, and other tasks wait
# for it. (a) One task: a check at dispatch passes, and its inference noted another, failing member in code inferred to a
# constant, which Julia runs with no compile and so no drain: the use raises. (b) Two tasks: a failed member asked again is
# checked really once it is declared; code that check infers does not run on another task before the check's answer.
if Threads.nthreads() < 3 # (b) needs a second thread: the gate runs itself again with three
    exit(run(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 3 --project=$(Base.active_project()) $(@__FILE__)`)).exitcode)
end
using TraitWorld
@trait Grow8 begin
    gsz(x::Grow8)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow8 FW{P} where {P}
nsp(@nospecialize(x::Grow8)) = gsz(x)
@noinline g(n) = nsp(FW(n))
const N = 30
ops = [Symbol(:op, i) for i in 1:N]
Core.eval(Main, :(@trait Early begin; aop(x::Early)::Int; $([:($o(x::Early)::Int) for o in ops]...); zop(x::Early)::Int; end))
@trait One begin
    eop(x::One)::Int
end
struct O2; end; eop(::O2) = 1; @implement One O2
struct E{P}; x::P; end
eop(e::E) = (g(e.x); 1)
@implement One E{P} where {P}
mark(@nospecialize(x::One)) = 0
const res = Any[nothing, nothing]
mark(O2()); mark(O2()); const e1 = E(1)
mark(e1)                                       # (statements run interpreted: no inference, so no drain, before the use)
try; res[1] = g(1); catch err; res[1] = err; end
try; res[2] = g(1); catch err; res[2] = err; end
all(x -> x isa ImplementError, res) || error("n178_check_answers_its_notes: (a) the failing member's use gives ", res)
@noinline help(x::Early) = 7
h(x, ::Val{0}) = 1
h(x, ::Val{n}) where {n} = (s = 0; for y in (x, (x, n), Val(n)); s += length(string(typeof(y))); end; s % 7 + h((x,), Val(n - 1)))
wrong = 0
for k in 1:8
    E, G, V = Symbol(:E, k), Symbol(:g, k), Symbol(:v, k)
    Core.eval(Main, quote
        struct $E{P} <: Early; x::P; end
        @noinline $G(e) = help(e)
        aop(e::$E) = $G(e) + 1
        $([:($o(e::$E) = h(($k, $i), Val(6))::Int) for (i, o) in enumerate(ops)]...)
        zop(e::$E) = 1.5
        @noinline $V(x::Early) = 0
    end)
    x = Base.invokelatest(getglobal(Main, E), 1); gg = getglobal(Main, G); v = getglobal(Main, V)
    try; Base.invokelatest(v, x); error("n178: used before its declaration"); catch e; e isa ImplementError || rethrow(); end
    Core.eval(Main, :(@implement Early $E{P} where {P}))
    t = Threads.@spawn try; Base.invokelatest(v, x); catch e; e; end
    t0 = time_ns(); while time_ns() - t0 < 20 * 10^6; GC.safepoint(); end
    r = try; Base.invokelatest(gg, x); catch e; e; end
    fetch(t) isa ImplementError || error("n178: the check did not fail")
    r isa ImplementError || (global wrong += 1)
end
wrong == 0 || error("n178_check_answers_its_notes: (b) ", wrong, " of 8 uses of a member under check gave a value")
println("n178_check_answers_its_notes: OK")
