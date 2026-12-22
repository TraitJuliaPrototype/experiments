# w352b (E-740): what an ended block costs: N top-level blocks one after another, each with a use of a member at a new type that
# fails (`fail`: the block is ended and inferred again) or passes (`pass`); ms per block and the growth of the resident
# memory per block. `endcost.jl <fail|pass> <N> [extra statements]`
using RP
using RP: run1, nspf, nspg
const way = ARGS[1]; const N = parse(Int, ARGS[2]); const X = parse(Int, get(ARGS, 3, "0"))
rss() = parse(Int, split(read("/proc/self/statm", String))[2]) * 4096
const f = way == "fail" ? nspf : nspg
block(k) = Expr(:block, :(s = 0), :(for i in 1:2; s += i; end), [:(s += length(string(s + $j))) for j in 1:X]..., :(run1($f, Val($k))))
go(r) = for k in r; Core.eval(Main, :(let; $(block(k)); end)); end
go(1:50); GC.gc(); GC.gc()
const r0 = rss(); const t0 = time_ns()
go(51:50+N)
const t = (time_ns() - t0) / 1e6 / N; GC.gc(); GC.gc()
println("endcost: ", way, " X=", X, ": ", N, " blocks, ", round(t; digits = 2), " ms per block, resident memory +", round((rss() - r0) / N / 1024; digits = 1), " kB per block, live heap ", round(Base.gc_live_bytes() / 2^20; digits = 0), " MB")
