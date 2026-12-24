using Uncertain, RingBuffers, Numerics
const C = ARGS[1]; const V = Vector{Measurement{Float64}}; const X = Vector{Float64}
direct(xs, ms) = linefit(xs, ms)
rt(f, a...) = println("   ", f, " ", a, " -> ", Base.return_types(f, Tuple{a...}))
if C == "fitted-first"; rt(Numerics.fitted, V, V); rt(direct, X, V)
elseif C == "direct-first"; rt(direct, X, V); rt(Numerics.fitted, V, V); rt(linefit, X, V)
elseif C == "linefit-first"; rt(linefit, X, V); rt(Numerics.fitted, V, V)
elseif C == "floats"; rt(direct, X, X); rt(direct, Vector{Int}, X)
elseif C == "average"; rt(Numerics.average, V); rt(direct, X, V)
elseif C == "iterate"; rt(iterate, V); rt(direct, X, V)
elseif C == "oftype"; rt(oftype, Measurement{Float64}, Float64); rt(direct, X, V)
elseif C == "vector"; rt(Numerics.vector, V); rt(direct, X, V)
elseif C == "member"; println(Measurement{Float64} <: Numerics.FloatLike); rt(direct, X, V)
elseif C == "used"; 1.0 ± 0.1 + 1.0 ± 0.2; Numerics.mean([1.0 ± 0.1]); rt(direct, X, V)
elseif C == "eltypeV"; rt((a) -> Numerics.fitted(a, a), V)
elseif C == "sum"; rt((a) -> sum(abs2(y - x) for (x, y) in zip(a, a)), V); rt(direct, X, V)
end
