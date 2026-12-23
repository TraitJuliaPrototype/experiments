# fuzz.jl without a member or a trait, for plain Julia: tasks that compile, yield, sleep, lock and spawn under single interrupts.
# Does a task get lost? Also run on the merged build. ARGS: seed, number of interrupts
using Random
const SEED = parse(Int, ARGS[1]); const N = parse(Int, ARGS[2])
const KEY = Threads.Atomic{Int}(10^6 * (SEED + 1)); newkey() = Threads.atomic_add!(KEY, 1)
pf3(::Val{k}, x) where {k} = x > 0 ? string(x, k) : "neg"
pf2(v, x) = (s = 0; for i in 1:3; s += length(pf3(v, x + i)); end; s)
pf1(v, x) = pf2(v, x) > 0 ? "ok" : "bad"
const lk = ReentrantLock()
function act(rng, d)
    k = newkey(); op = rand(rng, 1:11)
    if op <= 4; Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; pf1(Val($k), 1); end))
    elseif op <= 6; Base.return_types(pf1, (Val{k}, Int)); Base.invokelatest(pf1, Val(k), 1)
    elseif op <= 8; Base.invokelatest(pf1, Val(k), 1)
    elseif op == 9; yield(); sleep(0.001 * rand(rng))
    elseif op == 10; lock(() -> (yield(); nothing), lk)
    elseif d < 2; fetch(Threads.@spawn act($rng, $d + 1))
    end
end
const STOP = Threads.Atomic{Bool}(false); const GO = Threads.Atomic{Bool}(false)
prog(s) = (rng = Xoshiro(s); while !STOP[]; try act(rng, 0) catch e end; end)
usleep(n) = ccall(:usleep, Cint, (Cuint,), n)
function sender()
    rng = Xoshiro(SEED + 99); while !GO[]; usleep(1000); GC.safepoint(); end
    for _ in 1:N; usleep(rand(rng, 1000:60000)); GC.safepoint(); ccall(:kill, Cint, (Cint, Cint), getpid(), 2); GC.safepoint(); end
    STOP[] = true
end
alldone(ts) = (for t in ts; istaskdone(t) || return false; end; true)
function waitall(ts, s)
    t0 = time(); bad = 0
    while time() - t0 < s
        try; try; GO[] = true; while time() - t0 < s; alldone(ts) && return bad; yield(); end; catch e; e isa InterruptException || (bad += 1); end; catch e; end
    end
    return bad
end
Base.exit_on_sigint(false); rw = Xoshiro(SEED); for _ in 1:40; act(rw, 0); end
snd = Task(sender); snd.sticky = true; ccall(:jl_set_task_tid, Cint, (Any, Cint), snd, Threads.nthreads(:interactive) + Threads.nthreads(:default) - 1); schedule(snd)
here = [(@async prog(100SEED + i)) for i in 1:3]; there = [Threads.@spawn(prog(100SEED + 50 + i)) for i in 1:3]
const ALL = Task[snd; here; there]; bad = -1
for _ in 1:50; try; global bad = waitall(ALL, 60); break; catch; end; end
left = count(!istaskdone, ALL)
ccall(:jl_safe_printf, Cvoid, (Cstring,), left == 0 && bad == 0 ? "all end\n" : string(left == 0 ? "all end" : "tasks that never end: $(left == 1 ? 1 : ">1")", bad > 0 ? ", main's yield raises" : "", "\n"))
ccall(:_exit, Cvoid, (Cint,), 0)
