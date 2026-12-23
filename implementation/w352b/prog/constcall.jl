# w352b (E-748): a failed member's use under calls with constant arguments, whose code (`codeinst_as_edge`) is never cached:
# an ended callee must end the callers through it. Two tasks make the first use at the same moment; the main task's use is in
# a function (it keeps edges) or a block. `julia -t 3 constcall.jl <func|block> <seconds> <busy iterations of the tasks>`
# Rule: every use raises the member's ImplementError, never 1.5; the passing member gives 2.
using RP
using RP: nsp, FW, GW, run1
const way = ARGS[1]; const SECS = parse(Float64, ARGS[2]); const D = parse(Int, ARGS[3])
k1(x, b) = b === :go ? nsp(x) : b === :no ? 0.0 : k1(x, :no)
k2(x, b) = b === :go ? (k1(x, :go), 1)[1] : k1(x, b)
k3(x, b, c) = c > 2 ? k2(x, b) : c + 0.0
of(n) = k3(FW(n), :go, 3)
og(n) = k3(GW(n), :go, 3)
const stop = Threads.Atomic{Bool}(false); const cur = Threads.Atomic{Int}(0)
busy(n) = (s = 0.0; for i in 1:n; s += sin(i); end; s)
ts = [Threads.@spawn((last = 0; while !stop[]; k = cur[]; if k > last; last = k; D > 0 && busy(D * i); run1(isodd(k + i) ? of : (n -> k2(FW(n), :go)), Val(k)); else GC.safepoint(); end; end)) for i in 1:2]
function main()
    n = 0; wrong = String[]; t0 = time()
    while time() - t0 < SECS
        n += 1; f = Symbol(:h, n)
        Core.eval(Main, :($f(x) = (for i in 1:1; end; (run1(of, x), run1(og, 3)))))
        Threads.atomic_xchg!(cur, n)
        r = try way == "func" ? Base.invokelatest(getglobal(Main, f), Val(n)) :
                Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(of, Val($n)), run1(og, 3)); end)) catch e; ("other " * first(sprint(showerror, e), 60), "") end
        startswith(r[1], "raised Impl") && r[2] == "2" || push!(wrong, string(n, ": ", r))
    end
    println("constcall: ", way, " D=", D, ": ", n, " in ", SECS, " s, wrong ", length(wrong), isempty(wrong) ? "" : "; first " * join(first(wrong, 3), " ; "))
end
main(); stop[] = true
