# permute.jl <seed>: 30 calls across the packages, each from a function of its own, inferred (as a compile request) in the order of the seed (0: as written). Then the result
# type and the effect "no call left to dispatch" of each caller, and of every instance of the packages' own methods. The same lines for every seed: the inference does not depend on the order.
using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables, Random
const M = Measurement{Float64}; const V = Vector{M}; const X = Vector{Float64}; const RB = RingBuffer{M}; const S = parse(Int, ARGS[1])
c1(v) = sum(v); c2(v) = maximum(v); c3(v) = rolling(weightedmean, v, 2); c4(v) = weightedmean(v); c5(v) = countmap(v); c6(v) = groupby(m -> value(m) > 2, v); c7(v) = mean(v); c8(v) = std(v)
c9(v) = median(v); c10(v) = quantile(v, 0.25); c11(v) = standardize!(copy(v)); c12(xs, v) = linefit(xs, v); c13(v) = linefit(v, v); c14(xs, v) = Interpolant(xs, v)(1.5); c15(xs, v) = trapezoid(xs, v)
c16(a) = bisect(x -> x * x - a, a, a; tol = 1e-6); c17(a) = last(integrate((u, t) -> -u, a, (0.0, 1.0))); c18(v) = rollingmean(v, 2); c19(v) = sort(v); c20(v) = string(table(v)); c21(a) = abs2(a) + sqrt(a)
c22(v) = SortedMap([m => i for (i, m) in enumerate(v)]); c23(v) = groupby(iseven, v); c24(v) = mapvalues(median, groupby(iseven, v)); c25(a, b) = a < b ? a / b : a * b; c26(v) = string(section!(Report("r"), "m", v))
c27(v) = sum(abs2, v); c28(v) = sum(x -> sum(y -> y * x, v), v); c29(vv) = sum(sum, vv); c30(xs, v) = predict(linefit(xs, v), 2.0)
calls = Any[(c1, RB), (c2, RB), (c3, V), (c4, RB), (c5, V), (c6, V), (c7, V), (c8, V), (c9, V), (c10, V), (c11, V), (c12, X, V), (c13, V), (c14, X, V), (c15, X, V), (c16, M), (c17, M), (c18, V), (c19, V), (c20, V),
            (c21, M), (c22, V), (c23, Vector{Int}), (c24, Vector{Int}), (c25, M, M), (c26, M), (c27, V), (c28, V), (c29, Vector{V}), (c30, X, V)]
order = S == 0 ? collect(1:length(calls)) : randperm(Xoshiro(S), length(calls))
length(ARGS) > 1 && (order = [parse(Int, ARGS[2])])
for i in order; precompile(calls[i][1], calls[i][2:end]); end
nodyn(c) = hasproperty(Core.Compiler.decode_effects(c.ipo_purity_bits), :nodyncall) ? Core.Compiler.decode_effects(c.ipo_purity_bits).nodyncall : true
function code(m)
    c = isdefined(m, :cache) ? m.cache : nothing
    while c !== nothing && !(c.owner === nothing && c.max_world == typemax(UInt)); c = isdefined(c, :next) ? c.next : nothing; end
    c === nothing ? nothing : (c.rettype, nodyn(c))
end
for i in sort(order); f, a... = calls[i]; for m in Base.specializations(only(methods(f))); m === nothing || println("CALL c", i, "\t", code(m)); end; end
out = String[]
for P in (Uncertain, RingBuffers, SortedMaps, Numerics, TextTables), n in names(P; all = true)
    isdefined(P, n) || continue; f = getfield(P, n); (f isa Function || f isa Type) && parentmodule(f) === P || continue
    for me in methods(f), m in Base.specializations(me); m === nothing && continue; c = code(m); c === nothing || push!(out, string("INST ", m.specTypes, "\t", c)); end
end
foreach(println, sort!(unique!(out)))
