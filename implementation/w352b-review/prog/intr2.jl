# w352b-review (E-788): interrupts, and the counts after them, read from the probe build (jl_w352r_state). As w352b's intr.jl: SIGINT
# every few ms while the main task evaluates failing uses; then the counts, then blocks on this task, then the same on another
# thread's task within a limit. `julia -t 3 intr2.jl <seconds> <gap ms>`
using RP
using RP: run1, nsp, nspf, nspg, FW, GW
Base.exit_on_sigint(false)
st() = [ccall(:jl_w352r_state, Cint, (Cint,), i) for i in 0:4]
const names = "(checks running, asks, inferring, notes, this task's timing)"
const F = joinpath(tempdir(), "w352r-intr-$(getpid())"); const SECS = parse(Float64, ARGS[1]); const GAP = parse(Float64, ARGS[2])
fs(x::RP.Grow, y) = 1
rs(k) = [(k += 1; Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end))) for _ in 1:20]
bad(v) = count(r -> !(startswith(r[1], "raised Impl") && r[2] == "2"), v)
st(); bad(rs(5000))
const c = run(pipeline(`bash -c "while kill -0 $(getpid()) 2>/dev/null && [ ! -e $(F) ]; do kill -INT $(getpid()); sleep $(GAP/1000); done"`); wait = false)
n = 0; hit = 0; wrong = 0; t0 = time()
while time() - t0 < SECS
    global n, hit, wrong
    try
        n += 1
        r = isodd(n) ? Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($n)); end)) : run1(x -> Base.invokelatest(fs, x, 1), FW(Val(n)))
        startswith(r, "raised") || (wrong += 1)
    catch e
        hit += 1
    end
end
while true; try touch(F); break; catch; end; end
while true; try wait(c); sleep(0.2); break; catch; end; end
println("intr2: ", n, " uses, interrupted ", hit, ", wrong ", wrong, "; counts after ", st(), " ", names); flush(stdout)
t = Threads.@spawn bad(rs(10^6)); t1 = time(); while !istaskdone(t) && time() - t1 < 20; sleep(0.1); end
println("intr2: another task: ", istaskdone(t) ? "wrong $(fetch(t)) of 20 in $(round(time() - t1; digits = 1)) s" : "NOT DONE in 20 s", "; counts ", st()); flush(stdout)
a = bad(rs(10^7)); println("intr2: this task: wrong ", a, " of 20; counts ", st()); flush(stdout)
ccall(:_exit, Cvoid, (Cint,), 0)
