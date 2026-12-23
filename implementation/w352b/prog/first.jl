# w352b (E-741): blocks that fold a member through a function with no `try` (no edge to it), while B other tasks make the
# member's FIRST use at the same moment, by dispatch: no kept answer, so no failed member asked again.
# `julia -t <B+1> first.jl <fail|pass> <seconds> <B> <latest start of the others in µs>`. Rule: FW raises, GW gives 2; and each check of a member runs
# once by the runtime's count (no second check beside the first).
using RP
using RP: run1, nsp, FW, GW
const way = ARGS[1]; const SECS = parse(Float64, ARGS[2]); const B = parse(Int, ARGS[3]); const D = parse(Int, ARGS[4])
const M = way == "fail" ? FW : GW
fs(x::RP.Grow, y) = 1
const stop = Threads.Atomic{Bool}(false); const cur = Threads.Atomic{Int}(0)
const bad = Threads.Atomic{Int}(0)
Base.invokelatest(fs, GW(1), 1); run1(x -> fs(x, 1), FW(1))
function other(id)
    last = 0
    while !stop[]
        n = cur[]
        if n > last
            last = n; x = M(Val(n)); t = time_ns() + 1000 * mod(n * 7919 * id, D + 1)
            while time_ns() < t; GC.safepoint(); end
            ok = try Base.invokelatest(fs, x, 1); way == "pass" catch; way == "fail" end
            ok || Threads.atomic_add!(bad, 1)
        end
        GC.safepoint()
    end
end
for i in 1:B; Threads.@spawn other(i); end
function main()
    wrong = String[]; n = 0; t0 = time(); slow = 0.0
    while time() - t0 < SECS
        n += 1; g = Symbol(:g, n)
        Core.eval(Main, :($g(x) = nsp($M(x))))
        t1 = time()
        Threads.atomic_xchg!(cur, n)
        r = try string(Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; $g(Val($n)); end))) catch e; RP.short(e) end
        slow = max(slow, time() - t1)
        (way == "fail" ? startswith(r, "raised Impl") : r == "2") || push!(wrong, string(n, ": ", first(r, 60)))
    end
    println("first: ", way, " B=", B, " D=", D, ": ", n, " in ", round(time() - t0; digits = 1), " s, slowest ", round(1000slow; digits = 0), " ms, wrong ", length(wrong), ", others' wrong ", bad[], isempty(wrong) ? "" : "; first " * join(first(wrong, 3), " ; "))
end
main(); stop[] = true
