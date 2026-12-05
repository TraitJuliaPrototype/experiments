# PE-38: what a call through a split's table allocates, again and again.
using SplitA, PlainA, TraitWorld
boxes = Dynamic{SplitA.Shape}[Dynamic{SplitA.Shape}(x) for x in SplitA.vals()]
pv = PlainA.vals()
for _ in 1:3; SplitA.total(boxes); PlainA.total(pv); end
a(v) = @allocated SplitA.total(v); p(v) = @allocated PlainA.total(v)
a(boxes); p(pv)
println("table: ", [a(boxes) for _ in 1:3], "  plain: ", [p(pv) for _ in 1:3])
one = boxes[1:1]; a(one)
println("one box: ", [a(one) for _ in 1:3])
