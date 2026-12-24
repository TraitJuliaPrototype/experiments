# the smallest programs around `map(groups) do g … end` that the build refuses
using TraitWorld, Statistics
fitdecay(hour, conc) = (k = -cov(hour, log.(conc)) / var(hour); c0 = exp(mean(log.(conc)) + k * mean(hour)); (; c0, k))
const CM = Vector{Union{Missing,Float64}}; const VI = Vector{Int}; const VF = Vector{Float64}; const VS = Vector{String}
m1(gs::VS) = length(map(g -> length(g), gs))
m2(gs::VS) = length(map(g -> (; a = 1.0, b = length(g)), gs))
m3(gs::VS, c::VF) = length(map(g -> sum(c[c .> length(g)]), gs))
m4(gs::VS, c::CM) = length(map(g -> sum(Float64.(c[.!ismissing.(c)])), gs))
m4b(gs::VS, c::CM) = length(map(g -> sum(collect(skipmissing(c))), gs))
m5(h::VI, c::VF) = fitdecay(h, c).k
m6(gs::VS, h::VI, c::VF) = length(map(g -> fitdecay(h, c), gs))
m7(gs::VS, h::VI, c::VF) = length([fitdecay(h, c) for g in gs])
m8(c::CM) = sum(Float64.(c[.!ismissing.(c)]))
m9(h::VI, c::VF) = cov(h, c)
m10(h::VI) = var(h)
m11(h::VI) = mean(h)
m12(c::CM) = length(Float64.(c))
m13(c::CM) = length(c[.!ismissing.(c)])
for (f, t...) in ((m1, VS), (m2, VS), (m3, VS, VF), (m4, VS, CM), (m4b, VS, CM), (m5, VI, VF), (m6, VS, VI, VF), (m7, VS, VI, VF), (m8, CM), (m9, VI, VF), (m10, VI), (m11, VI), (m12, CM), (m13, CM))
    r = fully_typed(f, t)
    println("== ", f, "  ", isfullytyped(r) ? "ok" : "refused")
    isfullytyped(r) || println(first(split(sprint(show, MIME"text/plain"(), r), "\n  settled at"), 1500))
end
