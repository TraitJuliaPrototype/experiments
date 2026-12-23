# w352-review (E-714): top-level blocks compiled while other threads run member checks. `julia -t 5 threads.jl <way> <T> <seconds>`
# T tasks loop in the background; the main task evaluates blocks one after another (each compiled as a thunk). The rule
# (compiler §10.4): a block's use of FW raises, never 1.5; GW gives 2; and each block ends.
#   refail   the tasks call an already failed member by dispatch (`try fs(FW(1)) catch end`): each call asks the hook again
#   shared   the tasks compile and run functions at the member the block uses for the first time at the same moment
#   quiet    no tasks (the control for the time per block)
#   func     as `shared`, but the main task's use is in a function compiled by dispatch, not a block
using RP
using RP: run0, run1, nspf, nspg, nsp, FW, GW
const way = ARGS[1]; const T = parse(Int, ARGS[2]); const SECS = parse(Float64, ARGS[3])
fs(x::RP.Grow, y) = 1
const stop = Threads.Atomic{Bool}(false)
const cur = Threads.Atomic{Int}(0)
run1(x -> fs(x, 1), FW(1))
bg_refail() = while !stop[]; try Base.invokelatest(fs, FW(1), 1) catch end; GC.safepoint(); end
bg_shared() = (last = 0; while !stop[]; k = cur[]; if k > last; last = k; run1(nspf, Val(k)); else GC.safepoint(); yield(); end; end)
tasks = way == "quiet" ? Task[] : [Threads.@spawn(way == "refail" ? bg_refail() : bg_shared()) for _ in 1:T]
sleep(0.2)
function main()
    n = 0; wrong = String[]; slow = 0.0; t0 = time()
    while time() - t0 < SECS
        n += 1
        t1 = time()
        r = if way == "func"
            f = Core.eval(Main, :(function $(Symbol(:fu, n))(); for i in 1:1; end; (run1(nspf, Val($n)), run1(nspg, 3)); end))
            Threads.atomic_xchg!(cur, n)
            Base.invokelatest(f)
        else
            ex = :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($n)), run1(nspg, 3)); end)
            Threads.atomic_xchg!(cur, n)
            Core.eval(Main, ex)
        end
        slow = max(slow, time() - t1)
        startswith(r[1], "raised Impl") && r[2] == "2" || push!(wrong, string(n, ": ", r))
    end
    dt = time() - t0
    println("threads: ", way, " T=", way == "quiet" ? 0 : T, ": ", n, " blocks in ", round(dt; digits = 1), " s (", round(1000dt / n; digits = 1), " ms each, slowest ",
            round(1000slow; digits = 0), " ms); wrong ", length(wrong), isempty(wrong) ? "" : "; first " * join(first(wrong, 3), " ; "))
end
main()
stop[] = true
