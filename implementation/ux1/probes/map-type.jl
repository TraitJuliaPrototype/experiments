# why `map(groups) do g … fitdecay(hour[rows], Float64.(conc[rows])) end` is a `Vector` to the build
using Statistics
fitdecay(hour, conc) = (k = -cov(hour, log.(conc)) / var(hour); c0 = exp(mean(log.(conc)) + k * mean(hour)); (; c0, k))
rt(f, t...) = println(rpad(string(f), 40), Base.promote_op(f, t...), "   ", Base.return_types(f, t))
const CM = Vector{Union{Missing,Float64}}; const VI = Vector{Int}; const VF = Vector{Float64}
rt(fitdecay, VI, CM); rt(fitdecay, VI, VF)
f1(c::CM, r) = c[r]; f2(c::CM, r) = Float64.(c[r]); f3(c::CM) = .!ismissing.(c); f4(g, s, c) = (g .== s) .& .!ismissing.(c)
f5(c::CM) = collect(skipmissing(c))
rt(f1, CM, BitVector); rt(f2, CM, BitVector); rt(f3, CM); rt(f4, Vector{String}, String, CM); rt(f5, CM)
g1(c) = cov(c, c); g2(c) = var(c); g3(c) = mean(c); g4(x, y) = cov(x, y); g5(c) = log.(c)
rt(g4, VI, VF); rt(g2, VI); rt(g3, VI); rt(g3, VF); rt(g5, VF); rt(g5, CM)
