# m391 (E-846, a control; no interrupt anywhere): two tasks evaluate blocks whose member fails, each a member of its own, while the
# main task does <what>: `define` a method again and again or `global` a new global (each a new world), `compile` a fresh function that uses no member, or
# `idle`.   julia -t 4,0 defrace.jl <seconds> <what>
using RP
using RP: run1, nspf, nspg
const SECS = parse(Float64, ARGS[1]); const WHAT = ARGS[2]
blk(k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end))
good(r) = startswith(r[1], "raised Impl") && r[2] == "2"
const stop = Threads.Atomic{Bool}(false); const made = Threads.Atomic{Int}(0); const wr = Threads.Atomic{Int}(0); const ex = Ref{Any}("")
busy(k) = while !stop[]; k += 1; r = blk(k); Threads.atomic_add!(made, 1); good(r) || (Threads.atomic_add!(wr, 1); ex[] = (k, r, blk(k))); end
pl(::Val{k}, x) where {k} = (s = x; for i in 1:k % 7; s += i; end; s)
function main_(n = 0)
    t0 = time()
    while time() - t0 < SECS
        n += 1
        WHAT == "define" && Core.eval(Main, :(dm(::Val{$n}) = $n))
        WHAT == "global" && Core.eval(Main, :($(Symbol(:gl, n)) = $n))
        WHAT == "compile" && Base.invokelatest(pl, Val(n), 1)
        t = time(); while time() - t < 0.005; GC.safepoint(); end
    end
    return n
end
blk(1); blk(2)
ts = [Threads.@spawn(busy($k)) for k in (2 * 10^6, 3 * 10^6)]
made0 = 0; n = 0; n = main_(); stop[] = true
while !all(istaskdone, ts); sleep(0.05); end
println("defrace: ", WHAT, " ", n, " times; ", made[], " uses, wrong ", wr[], " ", ex[])
