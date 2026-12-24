# order.jl <case> : one right call in a fresh session of a plain program, reached in different orders of inference (finding 660). The last word says how it went.
using Uncertain, RingBuffers, SortedMaps, Numerics
const C = ARGS[1]; ms = [1.0 ± 0.1, 3.0 ± 0.2, 2.0 ± 0.1]; xs = [0.0, 1.0, 2.0]
direct(xs, ms) = linefit(xs, ms)
after_mean(xs, ms) = (mean(ms); linefit(xs, ms))
after_ring(xs, ms) = (mean(RingBuffer(ms; capacity = 2)); linefit(xs, ms))
after_map(xs, ms) = (SortedMap([x => m for (x, m) in zip(xs, ms)]); linefit(xs, ms))
other(xs, ms) = (linefit(xs, ms); std(ms))
slope(xs, ms) = linefit(xs, ms).slope
roll(xs, ms) = rolling(weightedmean, ms, 2)
interp(xs, ms) = Interpolant(xs, ms)(1.5)
trap(xs, ms) = trapezoid(xs, ms)
quant(xs, ms) = median(ms)
fs = Dict("global" => () -> linefit(xs, ms), "direct" => direct, "after_mean" => after_mean, "after_ring" => after_ring, "after_map" => after_map, "other" => other,
          "slope" => slope, "roll" => roll, "interp" => interp, "trap" => trap, "quant" => quant)
r = try C == "global" ? linefit(xs, ms) : fs[C](xs, ms); "right" catch e; "RAISES " * first(replace(sprint(showerror, e), r"\s+" => " "), 400) end
println("CASE\t", C, "\t", r)
