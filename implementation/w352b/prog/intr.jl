# w352b (E-743): interrupts while members fail: a task sends this process SIGINT every few ms while the main task evaluates
# blocks whose members fail; then, with the interrupts off, 20 blocks that use no member must end, and a fresh failing and a
# fresh passing member answer rightly (no count left raised, no check left in progress). `julia -t 2 intr.jl <seconds> <gap ms>`
using RP
using RP: run1, nsp, nspf, nspg, FW, GW
Base.exit_on_sigint(false)
const F = joinpath(tempdir(), "w352b-intr-$(getpid())"); const SECS = parse(Float64, ARGS[1]); const GAP = parse(Float64, ARGS[2])
fs(x::RP.Grow, y) = 1
const on = Threads.Atomic{Bool}(true)
const c = run(pipeline(`bash -c "while kill -0 $(getpid()) 2>/dev/null && [ ! -e $(F) ]; do kill -INT $(getpid()); sleep $(GAP/1000); done"`); wait = false)
n = 0; hit = 0; wrong = 0; t0 = time()
while time() - t0 < SECS
    global n, hit, wrong
    try
        n += 1
        r = isodd(n) ? Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($n)); end)) : run1(x -> Base.invokelatest(fs, x, 1), FW(Val(n)))
        startswith(r, "raised") || (wrong += 1; wrong < 4 && println("intr: got ", first(r, 120)))
    catch e
        e isa InterruptException || (println("intr: other: ", first(sprint(showerror, e), 150)); wrong += 1)
        hit += 1
    end
end
while true; try touch(F); break; catch; end; end
while true; try wait(c); sleep(0.2); break; catch; end; end
println("intr: ", n, " uses, interrupted ", hit, ", wrong ", wrong); flush(stdout)
t1 = time()
for k in 1:20; Core.eval(Main, :(let s = 0; for i in 1:3; s += i * $k; end; s; end)); end
rs = [Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($(10^7 + k))), run1(nspg, Val($(10^7 + k)))); end)) for k in 1:20]
println("intr: after: ", round(time() - t1; digits = 1), " s, wrong ", count(r -> !(startswith(r[1], "raised Impl") && r[2] == "2"), rs))
