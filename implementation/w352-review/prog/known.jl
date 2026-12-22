# w352-review (E-715): a use, in a new block or function, of a member that has ALREADY failed, while one other task calls the
# same failed member in a loop. `julia -t 2 known.jl <block|func|fold> <seconds> <gap in µs>`. Each call at a failed member asks the hook
# again (about 4 µs; the gap: between two calls), and the answer kept is "in progress" meanwhile: inference then resolves the use and notes it. Rule: each raises.
# `fold`: the block folds the use through a function with no `try` (the stage's func2), so it keeps no edge to it.
using RP
using RP: run1, nsp, nspf, FW, GW
const way = ARGS[1]; const SECS = parse(Float64, ARGS[2]); const GAP = parse(Int, ARGS[3])
fs(x::RP.Grow, y) = 1
println("known: before: ", run1(x -> fs(x, 1), FW(1)), " | ", run1(nspf, 3))
const stop = Threads.Atomic{Bool}(false)
bg = Threads.@spawn(while !stop[]; try Base.invokelatest(fs, FW(1), 1) catch end; t = time_ns() + 1000GAP; while time_ns() < t; GC.safepoint(); end; end)
function main()
    wrong = String[]; n = 0; t0 = time()
    while time() - t0 < SECS
        n += 1; g = Symbol(:g, n)
        Core.eval(Main, :($g(x) = nsp(FW(x))))
        r = way == "fold" ? (try Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; $g(3); end)) catch e; RP.short(e) end) :
            way == "block" ? Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; a = run1($g, 3); b = sort!([string(j) for j in 1:3]; by = x -> (x, $n)); a; end)) :
            (Core.eval(Main, :($(Symbol(:h, n))() = (for i in 1:1; end; run1($g, 3)))); Base.invokelatest(getglobal(Main, Symbol(:h, n))))
        startswith(string(r), "raised Impl") || push!(wrong, string(n, ": ", first(repr(r), 60)))
    end
    println("known: ", way, ": ", n, " in ", round(time() - t0; digits = 1), " s, wrong ", length(wrong), isempty(wrong) ? "" : "; first " * join(first(wrong, 3), " ; "))
end
main(); stop[] = true
