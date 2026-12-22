# w352-review (E-719): the case `vs(x::Grow, ys...)` of the stage's E-708, amplified: 4,000 new `Val` types per function, F
# functions; ms per function, first calls and again, and the instances and instructions-relevant state. `vs.jl <F>`
using RP; using RP: GW, Grow
const F = parse(Int, ARGS[1])
@noinline loop(h, g, vals) = (t0 = time_ns(); s = 0; for v in vals; s += Base.inferencebarrier(h)(g, v)::Int; end; (time_ns() - t0) / 1e6)
for f in 1:F; @eval ($(Symbol(:vs, f))(x::Grow, ys...) = 1); @eval ($(Symbol(:vs, f))(x::Grow, y::Int) = 3); end
const vals = Any[Val(i) for i in 1:4000]; const g = GW(1)
for f in (:vs1, :vs2); h = getglobal(Main, f); loop(h, g, vals[1:50]); end; GC.gc()
a = Float64[]; b = Float64[]
for f in 3:F; h = getglobal(Main, Symbol(:vs, f)); push!(a, loop(h, g, vals)); push!(b, loop(h, g, vals)); end
med(v) = sort(v)[cld(length(v), 2)]
m = first(methods(getglobal(Main, :vs3)).ms); ms = filter(m -> m.isva, methods(getglobal(Main, :vs3)).ms)[1]
println("vs: first ", round(med(a); digits = 2), " again ", round(med(b); digits = 3), " ms (medians of ", F - 2, "); instances ", count(x -> true, Base.specializations(ms)))
