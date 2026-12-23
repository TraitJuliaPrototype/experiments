# w352-review (E-714): as threads.jl's refail, but the block uses no member at all: `pass.jl <T> <N>` evaluates N blocks
# while T tasks call an already failed member (T > 0), or, for T = -1, while one task makes the first use of a new member type
# after another, each passing its check. What a block's compile pays for other tasks' checks (C-201).
using RP
using RP: run1, FW, GW
const T = parse(Int, ARGS[1]); const N = parse(Int, ARGS[2])
fs(x::RP.Grow, y) = 1
run1(x -> fs(x, 1), FW(1))
const stop = Threads.Atomic{Bool}(false)
const nfirst = Ref(0)
stream() = for i in 1:10^6; stop[] && return; Base.invokelatest(fs, GW(Val(i)), 1); nfirst[] = i; GC.safepoint(); end
ts = T == -1 ? [Threads.@spawn(stream())] : [Threads.@spawn(while !stop[]; try Base.invokelatest(fs, FW(1), 1) catch end; GC.safepoint(); end) for _ in 1:T]
sleep(0.2)
times = Float64[]
for k in 1:N
    t0 = time_ns()
    Core.eval(Main, :(let s = 0; for i in 1:3; s += i * $k; end; s; end))
    push!(times, (time_ns() - t0) / 1e6)
    println("pass: T=$T block $k: $(round(times[end]; digits = 1)) ms"); flush(stdout)
end
stop[] = true
sort!(times)
println("pass: T=$T: $N blocks, median ", round(times[cld(N, 2)]; digits = 2), " ms, max ", round(times[end]; digits = 1), " ms, sum ", round(sum(times); digits = 0), " ms; first uses made meanwhile ", nfirst[])
