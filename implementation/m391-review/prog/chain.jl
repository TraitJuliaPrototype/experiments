# m391-review (E-874), of finding 494's fix: a chain of callers, each its own instance, over a member that fails, asked by three tasks at once
# while the main task defines methods (its insertions hold the lock that a promotion takes); every depth of the chain is asked by itself too, by
# another task, in the worlds in between. No answer may be the refused value's.      julia -t 5,0 chain.jl <seconds> [define|none]
using RP
using RP: run1, nsp, FW, GW
c0(v) = nsp(FW(v)); @noinline c1(v) = c0(v) + 1; @noinline c2(v) = c1(v) + 1; @noinline c3(v) = c2(v) + 1; @noinline c4(v) = c3(v) + 1; @noinline c5(v) = c4(v) + 1
const FS = (c0, c1, c2, c3, c4, c5)
const S = parse(Float64, ARGS[1]); const DEF = !("none" in ARGS)
const stop = Threads.Atomic{Bool}(false); const N = Threads.Atomic{Int}(0); const W = Threads.Atomic{Int}(0); const KEEP = Threads.Atomic{Int}(0)
const ROUND = Threads.Atomic{Int}(0); const FIRST = Ref{Any}(nothing); const HERE = Threads.Atomic{Int}(0); const NT = 4
good(r) = startswith(r, "raised Impl")
blk(d, k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1($(FS[d]), Val($k)); end))
function one(me)
    r = 0
    while true
        r += 1; Threads.atomic_add!(HERE, 1); while ROUND[] < r; stop[] && return; GC.safepoint(); yield(); end
        d = (me + r) % 6 + 1       # the same key for all, each another depth
        t = time_ns(); while time_ns() - t < 1000 * ((me * r * 7919) % 300); end
        for x in (isodd(me) ? blk(d, r) : Base.invokelatest(run1, FS[d], Val(r)),)
            Threads.atomic_add!(N, 1)
            good(x) || (Threads.atomic_add!(W, 1); y = blk(d, r); good(y) || Threads.atomic_add!(KEEP, 1); FIRST[] === nothing && (FIRST[] = (r, d, me, x, y)))
        end
    end
end
for d in 1:6; blk(d, -d); Base.invokelatest(run1, FS[d], Val(-10 - d)); end
ts = [Threads.@spawn one($i) for i in 1:NT]
function drive()
    t0 = time(); n = 0
    while time() - t0 < S
        while HERE[] < NT * (ROUND[] + 1) && time() - t0 < S + 30; GC.safepoint()
            DEF && (n += 1; Core.eval(Main, :($(Symbol(:oth, n % 7))(::Val{$n}) = $n)))
        end
        Threads.atomic_add!(ROUND, 1)
    end
    stop[] = true; n
end
n = drive(); foreach(wait, ts)
println("chain ", DEF ? "define" : "none", ": ", ROUND[], " rounds, ", N[], " answers beside ", n, " definitions; wrong ", W[], ", of them again wrong ", KEEP[], " ", FIRST[])
