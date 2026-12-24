# a `map` whose result is then used by its elements: the build knows it only as `Vector`
using TraitWorld, Statistics
fitdecay(hour, conc) = (k = -cov(hour, log.(conc)) / var(hour); c0 = exp(mean(log.(conc)) + k * mean(hour)); (; c0, k))
const VI = Vector{Int}; const VF = Vector{Float64}; const VS = Vector{String}
o1(gs::VS) = (f = map(g -> 1.0 * length(g), gs); sum([x + 1 for x in f]))
o2(gs::VS) = (f = map(g -> (; k = 1.0 * length(g)), gs); sum([x.k for x in f]))
o3(gs::VS, c::VF) = (f = map(g -> sum(c), gs); sum([x + 1 for x in f]))
o4(gs::VS, c::VF) = (f = map(g -> sum(log.(c)), gs); sum([x + 1 for x in f]))
o5(gs::VS, c::VF) = (f = map(g -> mean(c), gs); sum([x + 1 for x in f]))
o6(gs::VS, h::VI, c::VF) = (f = map(g -> cov(h, c), gs); sum([x + 1 for x in f]))
o7(gs::VS, h::VI) = (f = map(g -> var(h), gs); sum([x + 1 for x in f]))
o8(gs::VS, h::VI) = (f = map(g -> mean(h), gs); sum([x + 1 for x in f]))
o9(gs::VS, h::VI, c::VF) = (f = map(g -> fitdecay(h, c), gs); sum([x.k for x in f]))
o10(gs::VS, h::VI, c::VF) = (f = [fitdecay(h, c) for g in gs]; sum([x.k for x in f]))
o11(gs::VS, h::VI, c::VF) = (f = [fitdecay(h, c) for g in gs]; s = 0.0; for x in f; s += x.k; end; s)
o12(gs::VS, group::VS) = (f = map(g -> sum(group .== g), gs); sum([x + 1 for x in f]))
for (f, t...) in ((o1, VS), (o2, VS), (o3, VS, VF), (o4, VS, VF), (o5, VS, VF), (o6, VS, VI, VF), (o7, VS, VI), (o8, VS, VI), (o9, VS, VI, VF), (o10, VS, VI, VF), (o11, VS, VI, VF), (o12, VS, VS))
    r = fully_typed(f, t)
    println("== ", rpad(f, 4), "  ", isfullytyped(r) ? "ok" : "refused", "   ", Base.promote_op(f, t...))
    isfullytyped(r) || println("   ", split(sprint(show, MIME"text/plain"(), r), "\n")[2])
end
