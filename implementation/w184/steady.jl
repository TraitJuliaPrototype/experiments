# PE-38: a call through a split's table, again. `total` over 64 boxes of 64 member types (SplitA's image, targets
# ahead), timed over many runs, and profiled; PlainA's dynamic dispatch beside it.
#     julia --project=experiments/implementation/w184/env experiments/implementation/w184/steady.jl
using SplitA, PlainA, TraitWorld, Profile
boxes = Dynamic{SplitA.Shape}[Dynamic{SplitA.Shape}(x) for x in SplitA.vals()]
pv = PlainA.vals()
SplitA.total(boxes); PlainA.total(pv)
function bench(f, v, n)
    t = time_ns(); s = 0.0
    for _ in 1:n; s += f(v); end
    return (time_ns() - t) / n / length(v), s
end
for _ in 1:3
    a = bench(SplitA.total, boxes, 20_000)[1]; b = bench(PlainA.total, pv, 20_000)[1]
    println("per call: table ", round(a, digits = 1), " ns, plain dispatch ", round(b, digits = 1), " ns")
end
println("allocations per total: table ", @allocated(SplitA.total(boxes)), ", plain ", @allocated(PlainA.total(pv)))
Profile.clear(); Profile.init(n = 10^7, delay = 0.0001)
@profile bench(SplitA.total, boxes, 50_000)
Profile.print(IOContext(stdout, :displaysize => (60, 200)); format = :flat, sortedby = :count, mincount = 30, noisefloor = 2)
