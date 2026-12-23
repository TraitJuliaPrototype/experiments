# m391 (E-846): as intr3, while two more tasks on threads of their own use members of their own all the time: single interrupts,
# each awaited in the program's own `try` on the main task; the others' answers, that both end, then 20 blocks here and there.
#   julia -t 4,0 intr4.jl <interrupts> <longest delay ms, -1 for no interrupt, -2 for the same pace with none: the controls>
using RP
using RP: run1, nsp, nspf, nspg, FW, GW
Base.exit_on_sigint(false)
const N = parse(Int, ARGS[1]); const DMAX = parse(Float64, ARGS[2])
blk(k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end))
good(r) = startswith(r[1], "raised Impl") && r[2] == "2"
rs(k) = [string(j, ": ", r) for j in k+1:k+20 for r in (blk(j),) if !good(r)]
fs(x::RP.Grow, y) = 1
kill(d) = d < 0 ? nothing : (t = time_ns(); while time_ns() - t < d * 1e6; end; ccall(:kill, Cint, (Cint, Cint), getpid(), 2))
spin() = (t = time_ns(); while time_ns() - t < 30 * 10^6; GC.safepoint(); ccall(:jl_cpu_pause, Cvoid, ()); end)
const stop = Threads.Atomic{Bool}(false); const made = Threads.Atomic{Int}(0); const wr = Threads.Atomic{Int}(0)
const first_wrong = Ref{Any}("")
function busy(k)
    while !stop[]
        k += 1; h = Threads.threadid(); r = try blk(k) catch e; ("other " * sprint(showerror, e), "") end
        Threads.atomic_add!(made, 1)
        # a wrong one: the same block again, the same use in a function, the threads before and after
        good(r) || (Threads.atomic_add!(wr, 1); first_wrong[] = (k, r, "again", blk(k), run1(x -> Base.invokelatest(fs, x, 1), FW(Val(k))), "threads", h, Threads.threadid()))
    end
end
one(k, d) = try
        Threads.@spawn kill($d)
        r = isodd(k) ? blk(k) : (run1(x -> Base.invokelatest(fs, x, 1), FW(Val(k))), "2")
        startswith(r[1], "raised Interrupt") && return true  # (taken by `run1`)
        good(r) || (Threads.atomic_add!(wr, 1); first_wrong[] = (k, r))
        -1.5 < DMAX < 0 || spin(); false
    catch e
        e isa InterruptException
    end
wait_(t, s) = (t0 = time(); while !istaskdone(t) && time() - t0 < s; ccall(:usleep, Cint, (Cuint,), 5000); GC.safepoint(); end; istaskdone(t))
# (no method and no global is made while the others run: a new world alone gives them wrong values, with no interrupt: finding 494,
# defrace.jl)
hits = 0; ends = false
all_end(ts) = all(t -> wait_(t, 25), ts)
rs(5000); DMAX < 0 || (one(10^5, 0.0); one(10^5 + 1, 0.0))
ts = [Threads.@spawn(busy($k)) for k in (2 * 10^6, 3 * 10^6)]
for k in 1:N; global hits += one(k, DMAX < 0 ? DMAX : DMAX * ((k * 0.6180339887) % 1.0)); end
stop[] = true; ends = all_end(ts)
println("intr4: ", N, " interrupts, taken ", hits, "; the others made ", made[], " uses, ", ends ? "end" : "DO NOT END in 25 s", "; wrong meanwhile ", wr[], " ", first_wrong[]); flush(stdout)
t = Threads.@spawn rs(10^6); d = wait_(t, 25); println("intr4: another task: ", d ? "ends, wrong $(length(fetch(t))) of 20 $(first(fetch(t), 2))" : "DOES NOT END in 25 s"); flush(stdout)
v = rs(10^7); println("intr4: this task: wrong ", length(v), " of 20 ", first(v, 2)); flush(stdout)
ccall(:_exit, Cvoid, (Cint,), 0)
