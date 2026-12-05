# W-184's baseline: PlainA, plain Julia's dynamic dispatch over 64 subtypes from a package image.
#     julia --project=experiments/implementation/w184/env experiments/implementation/w184/plain.jl
using PlainA
v = PlainA.vals()
PlainA.total(v[1:4])
Base.cumulative_compile_timing(true)
c0 = Base.cumulative_compile_time_ns()[1]
t1 = @elapsed PlainA.total(v)
c1 = Base.cumulative_compile_time_ns()[1]
t2 = @elapsed PlainA.total(v)
println("PlainA: first call over 64 types ", round(t1 * 1e3, digits = 2), " ms (compile ", round((c1 - c0) / 1e6, digits = 2), " ms); again ", round(t2 * 1e6, digits = 1), " µs")
