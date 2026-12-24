# loops.jl : hot loops, compiled: (window) a rolling window of measurements pushed through a ring buffer and averaged; (decay) 200000 steps of Runge-Kutta with
# a Dual number; beside them (stats) statistics of a vector, (counts) a sorted map filled. The best of 7 runs, and the bytes allocated.
isdefined(Main, :compiled_for) || (Base.find_package("TraitWorld") === nothing ? (compiled_for(f) = f) : @eval using TraitWorld)
using Uncertain, RingBuffers, SortedMaps, Numerics, Lab
iterate(RingBuffer{Measurement{Float64}}(1)); Base.return_types(Numerics.mean, Tuple{RingBuffer{Measurement{Float64}}})        # (finding 660)
function window(xs::Vector{Measurement{Float64}})
    rb = RingBuffer{Measurement{Float64}}(16); total = 0.0
    for x in xs
        push!(rb, x); total += value(mean(rb))
    end
    return total
end
decay(n) = (p = integrate((u, t) -> -(u * u), Dual(1.0, 1.0), (0.0, 10.0); steps = n, saveat = n); last(p)[2].val)
# the same with the opt-in to compiled code: the handed function by `compiled_for` (traits: full speed is asked for)
decayc(n) = (p = integrate(compiled_for((u, t) -> -(u * u)), Dual(1.0, 1.0), (0.0, 10.0); steps = n, saveat = n, stop = compiled_for((u, t) -> false)); last(p)[2].val)
stats(xs::Vector{Float64}) = std(xs) + median(xs) + linefit(xs, xs).slope + trapezoid(xs, xs)
counts(n) = (m = SortedMap{Int,Int}(); for i in 1:n; k = i * 7919 % 1009; m[k] = get(m, k, 0) + 1; end; length(m) + m[500])
function best(f, a); f(a); t = Inf; b = 0; for _ in 1:7; s = @timed f(a); t = min(t, s.time); b = s.bytes; end; return t, b; end
ms = [(sin(i) + 2) ± 0.1 for i in 1.0:100000.0]; xs = sort([sin(i) for i in 1.0:200000.0])
for (n, f, a) in (("window", window, ms), ("decay", decay, 200000), ("decayc", decayc, 200000), ("stats", stats, xs), ("counts", counts, 300000))
    r = try f(a) catch e; first(sprint(showerror, e), 200) end
    t, b = r isa String ? (NaN, 0) : best(f, a)
    println("LOOP\t", rpad(n, 7), "\t", round(1000t; digits = 3), " ms\t", b, " bytes\t", r)
end
