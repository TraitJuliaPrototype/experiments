# m391-review (E-870): random programs of tasks that yield, sleep, check members (with a hook that itself yields), reflect, compile,
# evaluate blocks, wait for each other and (LOADS=1) load packages; interrupted at random moments; then the whole state is read.
#   julia -t 3,1 fuzz.jl <seed> <none|once|force> <interrupts>
# `once`: one SIGINT at a time.  `force`: bursts of 6 within 30 ms, which Julia forces through every hold.
using RP, TraitWorld, Random
using RP: run1, nspf, nspg, FW, GW
Base.exit_on_sigint(false)
const SEED = parse(Int, ARGS[1]); const HOW = ARGS[2]; const N = parse(Int, ARGS[3]); const LOADS = get(ENV, "LOADS", "0") == "1"
const SO = ENV["RV_SO"]; const OFF = parse.(UInt, split(ENV["RV_OFF"], ","); base = 16); const BASE = UInt(cglobal(:jl_signal_pending)) - OFF[1]
cnt(i) = Int(unsafe_load(Ptr{Int32}(BASE + OFF[i])))
notes() = (p = unsafe_load(Ptr{Ptr{Cvoid}}(BASE + OFF[4])); p == C_NULL ? 0 : length(unsafe_pointer_to_objref(p)::Vector{Any}) ÷ 3)
emitted() = OFF[5] == 0 ? -1 : (p = unsafe_load(Ptr{Ptr{Cvoid}}(BASE + OFF[5])); p == C_NULL ? 0 : (m = unsafe_pointer_to_objref(p)::Memory{Any}; count(i -> isassigned(m, i), 2:2:length(m))))
threads() = (o = zeros(Int64, 6 * 64); n = ccall((:rv_threads, SO), Cint, (Ptr{Cvoid}, Ptr{Int64}, Cint), Ptr{Cvoid}(BASE + OFF[6]), o, 64); [Tuple(o[6i-5:6i]) for i in 1:n])
depth() = Int(ccall((:rv_depth, SO), Int64, ()))
usleep(us) = ccall(:usleep, Cint, (Cuint,), us)
say(x...) = (s = string(x...) * "\n"; ccall(:write, Cssize_t, (Cint, Cstring, Csize_t), 1, s, ncodeunits(s)))
const YIELDS = Threads.Atomic{Int}(0); const HOOKS = Threads.Atomic{Int}(0)
const HOOK = TraitWorld._member_hook
function hook(@nospecialize(T), @nospecialize(X))     # the library's, on a task that switches in the middle of the check
    Threads.atomic_add!(HOOKS, 1); r = rand(Xoshiro(HOOKS[] + 7919SEED), 1:6)
    r == 1 && (Threads.atomic_add!(YIELDS, 1); yield()); r == 2 && (Threads.atomic_add!(YIELDS, 1); sleep(0.001))
    x = HOOK(T, X); r == 4 && yield(); x
end
ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
const KEY = Threads.Atomic{Int}(10^6 * (SEED + 1)); newkey() = Threads.atomic_add!(KEY, 1)
const BAD = Threads.Atomic{Int}(0); const DONE = Threads.Atomic{Int}(0); const INT = Threads.Atomic{Int}(0); const OTHER = Threads.Atomic{Int}(0)
const FIRST = Ref{Any}(nothing); const FIRSTERR = Ref{Any}(nothing)
fs(x::RP.Grow, y) = 1
pf3(::Val{k}, x) where {k} = x > 0 ? string(x, k) : "neg"
pf2(v, x) = (s = 0; for i in 1:3; s += length(pf3(v, x + i)); end; s)
pf1(v, x) = pf2(v, x) > 0 ? "ok" : "bad"
const lk = ReentrantLock()
isint(e) = e isa InterruptException || (e isa TaskFailedException && isint(e.task.result)) || (e isa CompositeException && any(isint, e.exceptions))
isintr(r) = occursin("Interrupt", r)
expect(op, r, w) = (isintr(r) && return throw(InterruptException()); startswith(r, w) || (Threads.atomic_add!(BAD, 1); FIRST[] === nothing && (FIRST[] = (op, r, Threads.threadid()))))
function act(rng, d)     # one random step
    k = newkey(); op = rand(rng, 1:11)
    if op == 1; expect(op, run1(nspf, Val(k)), "raised Impl")
    elseif op == 2; expect(op, run1(nspg, Val(k)), "2")
    elseif op == 3; expect(op, Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($k)); end)), "raised Impl")
    elseif op == 4; expect(op, Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspg, Val($k)); end)), "2")
    elseif op == 5; Base.return_types(nspf, (Val{k},)); expect(op, run1(nspf, Val(k)), "raised Impl")
    elseif op == 6; expect(op, run1(x -> Base.invokelatest(fs, x, 1), FW(Val(k))), "raised Impl")
    elseif op == 7; expect(op, Base.invokelatest(pf1, Val(k), 1), "ok")
    elseif op == 8; Base.return_types(pf1, (Val{k}, Int)); expect(op, Base.invokelatest(pf1, Val(k), 1), "ok")
    elseif op == 9; yield(); sleep(0.001 * rand(rng))
    elseif op == 10; lock(() -> (yield(); nothing), lk)
    elseif d < 2; fetch(Threads.@spawn act($rng, $d + 1))   # (not on thread 1: a task that ends there leaves the thread to the scheduler, where an interrupt ends the program)
    end
    Threads.atomic_add!(DONE, 1)
end
const STOP = Threads.Atomic{Bool}(false)
function prog(s)
    rng = Xoshiro(s)
    while !STOP[]
        try act(rng, 0)
        catch e
            e1 = e
            while e1 isa TaskFailedException; e1 = e1.task.result; end
            if isint(e1); Threads.atomic_add!(INT, 1)
            else; Threads.atomic_add!(OTHER, 1); FIRSTERR[] === nothing && (FIRSTERR[] = first(string(typeof(e1), " ", e1), 200)); end
        end
    end
end
kill() = ccall(:kill, Cint, (Cint, Cint), getpid(), 2)
const GO = Threads.Atomic{Bool}(false); const SENT = Threads.Atomic{Int}(0); const T0 = time()
function sender()     # on a thread of its own, it never yields
    rng = Xoshiro(SEED + 99); while !GO[]; usleep(1000); GC.safepoint(); end
    for _ in 1:N
        usleep(rand(rng, HOW == "force" ? (1000:300000) : (1000:60000))); GC.safepoint()
        for _ in 1:(HOW == "none" ? 0 : HOW == "once" ? 1 : 6); kill(); HOW == "force" && usleep(5000); GC.safepoint(); end
        Threads.atomic_add!(SENT, 1)
        HOW == "force" && for _ in 1:12; usleep(100000); GC.safepoint(); end
    end
    STOP[] = true
end
# waits on this thread with its tasks running; an interrupt that lands here goes on
alldone(ts) = (for t in ts; istaskdone(t) || return false; end; true)
function waitall(ts::Vector{Task}, s, go = false)
    t0 = time(); r = false
    while !r && time() - t0 < s
        try; try; GO[] = go; while time() - t0 < s; alldone(ts) && break; yield(); end; r = true
            catch e; INT[] += 1; end
        catch e; end        # (an interrupt inside the handler above)
    end
    return alldone(ts)
end
waitall(Task[(@async throw(InterruptException()))], 0.1)
rw = Xoshiro(SEED); for _ in 1:60; act(rw, 0); end; threads(); depth(); cnt(2); notes(); emitted()
snd = Task(sender); snd.sticky = true; ccall(:jl_set_task_tid, Cint, (Any, Cint), snd, Threads.nthreads(:interactive) + Threads.nthreads(:default) - 1); schedule(snd)
here = [(@async prog(100SEED + i)) for i in 1:3]; there = [Threads.@spawn(prog(100SEED + 50 + i)) for i in 1:3]
const ALL = Task[snd; here; there]; fin = false
for _ in 1:50; try; global fin = waitall(ALL, parse(Float64, get(ENV, "ENDS", "80")), true); break; catch; end; end
say("fuzz ", SEED, " ", HOW, ": sent ", SENT[], ", steps ", DONE[], ", interrupts taken ", INT[], ", hook calls ", HOOKS[], " (switch ", YIELDS[], "), wrong ", BAD[], " ", FIRST[], ", other errors ", OTHER[], " ", FIRSTERR[], fin ? "" : "; TASKS DO NOT END: $(count(!istaskdone, [snd; here; there])) of 7, dead sender $(istaskfailed(snd))")
fin || say("fuzz ", SEED, " ", HOW, ": state ", (checks = cnt(2), asks = cnt(3), notes = notes()), " threads ", threads())
fin || ccall(:_exit, Cvoid, (Cint,), 4)
for i in 1:20; try; sleep(0.02); break; catch e; end; end
# after: whole?
st = (checks = cnt(2), asks = cnt(3), depth = depth() & 0b1110)
th = threads(); whole = st == (checks = 0, asks = 0, depth = 0) && all(t -> t[1] <= (0) && t[2] == 0 && t[3] == 0 && t[5] == 0, th)
later = String[]
for (nm, sp) in ((:here, f -> (@async f())), (:there, f -> Threads.@spawn f()))
    for i in 1:4
        t = sp(() -> (k = newkey(); (run1(nspf, Val(k)), run1(nspg, Val(k)), Base.invokelatest(pf1, Val(k), 1))))
        waitall(Task[t], 10) || (push!(later, "$nm: no end"); continue)
        r = try fetch(t) catch e; (first(sprint(showerror, e), 100),) end
        length(r) == 3 && startswith(r[1], "raised Impl") && r[2] == "2" && r[3] == "ok" || push!(later, "$nm: $r")
    end
end
# Ctrl-C still works: once, here
spin(s) = (t = time(); while time() - t < s; GC.safepoint(); end; "NOT thrown in $s s")
t1 = Ref(0.0); try spin(0.6) catch end
ctrlc = try; t1[] = time(); kill(); spin(3.0); catch e; e isa InterruptException ? "works" : string(typeof(e)); end
say("fuzz ", SEED, " ", HOW, ": ", whole && isempty(later) && ctrlc == "works" && BAD[] == 0 ? "WHOLE" : "NOT WHOLE", ": ", st, whole ? "" : " threads $th", " later ", later, "; Ctrl-C ", ctrlc, "; emitted ", emitted(), "; notes ", notes())
ccall(:_exit, Cvoid, (Cint,), 0)
