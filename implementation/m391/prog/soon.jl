# m391 (E-848): how soon Ctrl-C acts. One call of a few seconds, a SIGINT 0.3 s after its start (once), or one every 0.1 s from there
# (more), or none: when the call ends, counted from the first signal, and with what.  julia -t 3,0 soon.jl <case> once|more|none
using TraitWorld, RP
using RP: Grow, gsz, nspf, nspg, run1
Base.exit_on_sigint(false)
const CASE, HOW = ARGS
# one long inference: a body of 4,000 calls, each of an instance of its own
@noinline h(::Val{n}, x) where {n} = (s = x; for i in 1:3; s = muladd(s, i, n); end; s % 7)
@generated heavy(x, ::Val{N}) where {N} = Expr(:block, :(s = 0), [:(s += h(Val($i), x)) for i in 1:N]..., :(return s))
struct Slow{P}; x::P; end
RP.gsz(s::Slow) = heavy(s.x, Val(4000))::Int
@implement Grow Slow{P} where {P}
const HOOK = TraitWorld._member_hook
const ACT = Ref(:none)
function hook(@nospecialize(T), @nospecialize(X))     # the library's, after 3 s of the program's own on a chosen member
    a = ACT[]
    if a !== :none && T <: RP.GW
        ACT[] = :none
        t = time(); a === :sleep && sleep(3); a === :spin && while time() - t < 3; GC.safepoint(); end
    end
    return HOOK(T, X)
end
CASE in ("sleep", "spin", "wait") && ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
run1(nspg, Val(1)); run1(nspf, Val(1))
f = CASE == "inference" ? () -> Base.invokelatest(heavy, 1, Val(4000)) :
    CASE == "reflection" ? () -> Base.return_types(heavy, (Int, Val{4000})) :
    CASE == "check" ? () -> Base.invokelatest(RP.nsp, Slow(1)) :
    CASE in ("sleep", "spin") ? () -> run1(nspg, Val(2)) :
    CASE == "init" ? () -> Core.eval(Main, :(using QI)) :
    CASE == "wait" ? () -> Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspg, Val(3)); end)) : error("no such case")
const T1 = Ref(0.0); const stop = Threads.Atomic{Bool}(false)
kill() = ccall(:kill, Cint, (Cint, Cint), getpid(), 2)
const go = Threads.Atomic{Bool}(false)
function killer(how)     # started, and so compiled, before the call: a task that waits for a member's check compiles nothing
    while !go[]; ccall(:usleep, Cint, (Cuint,), 1000); GC.safepoint(); end
    t = time(); while time() - t < 0.3; ccall(:usleep, Cint, (Cuint,), 1000); GC.safepoint(); end
    how == "none" && return
    T1[] = time(); kill()
    while how == "more" && !stop[]; ccall(:usleep, Cint, (Cuint,), 100000); GC.safepoint(); stop[] || kill(); end
end
const kt = Threads.@spawn killer(HOW)
t = time(); while time() - t < 0.5; GC.safepoint(); end
# (compiled before: a block with a loop of its own waits for the check before it runs)
settle() = (t = time(); while ACT[] !== :none && time() - t < 20; GC.safepoint(); end)
other() = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspg, Val(2)); end))
const A1 = CASE in ("sleep", "spin") ? Symbol(CASE) : :none
function timed(f)
    ACT[] = A1; go[] = true; t0 = time()
    r = try; Base.invokelatest(f); "its value"; catch e; string(typeof(e)); end
    t1 = time(); stop[] = true
    return t0, t1, r
end
precompile(timed, (Function,)); precompile(timed, (typeof(f),)); precompile(other, ()); settle()
function all_()
    if CASE == "wait"; ACT[] = :spin; global w = Threads.@spawn other(); settle(); end
    return timed(f)
end
global w = nothing; precompile(all_, ())
t0, t1, r = all_()
println("soon: ", CASE, " ", HOW, ": ", HOW == "none" ? "$(round(t1 - t0; digits = 2)) s" : "ends $(round(t1 - T1[]; digits = 2)) s after the first signal", ", ", r)
CASE == "init" && println("soon: init ", HOW, ": the same `using` again: ", try; Core.eval(Main, :(using QI; QI.DONE[] ? "initialized" : "NOT initialized")); catch e; sprint(showerror, e); end)
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
