# W-184: the miss in a package image's session. SplitA: 64 members, `total` and each `area` in the image.
# SplitB: the same, and each member's split target (`_split_pointer` at the operation's signature) in the image.
#     julia --project=experiments/implementation/w184/env experiments/implementation/w184/image.jl SplitA|SplitB
P = Symbol(ARGS[1])
@eval using $P
M = getfield(Main, P)
using TraitWorld
boxes = Dynamic{M.Shape}[Dynamic{M.Shape}(x) for x in M.vals()]
M.total(boxes[1:4])
Base.cumulative_compile_timing(true)
c0 = Base.cumulative_compile_time_ns()[1]
t1 = @elapsed M.total(boxes)
c1 = Base.cumulative_compile_time_ns()[1]
t2 = @elapsed M.total(boxes)
println(P, ": first call over 64 types ", round(t1 * 1e3, digits = 2), " ms (compile ", round((c1 - c0) / 1e6, digits = 2), " ms); again ", round(t2 * 1e6, digits = 1), " µs")
