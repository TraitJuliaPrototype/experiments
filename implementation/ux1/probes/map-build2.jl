# narrowing: which part of attempt 4's `map` the build refuses
using TraitWorld, Statistics
fitdecay(hour, conc) = (k = -cov(hour, log.(conc)) / var(hour); c0 = exp(mean(log.(conc)) + k * mean(hour)); (; c0, k))
const CM = Vector{Union{Missing,Float64}}; const VI = Vector{Int}; const VF = Vector{Float64}; const VS = Vector{String}
n1(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(gs) do g
    rows = (group .== g) .& .!ismissing.(conc)
    fitdecay(hour[rows], Float64.(conc[rows]))
end; length(f))
n2(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(gs) do g
    rows = (group .== g) .& .!ismissing.(conc)
    length(rows)
end; length(f))
n3(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(gs) do g
    rows = group .== g
    fitdecay(hour[rows], Float64.(conc[rows]))
end; length(f))
n4(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(g -> fitdecay(hour, Float64.(conc)), gs); length(f))
n5(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(g -> sum(log.(Float64.(conc))), gs); length(f))
n6(gs::VS, group::VS, hour::VI, conc::VF) = (f = map(g -> fitdecay(hour[group .== g], conc[group .== g]), gs); length(f))
n7(gs::VS, group::VS, hour::VI, conc::VF) = (f = map(g -> fitdecay(hour[group .== g], conc[group .== g]), gs); sum([x.k for x in f]))
n8(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(gs) do g
    rows = (group .== g) .& .!ismissing.(conc)
    fitdecay(hour[rows], Float64.(conc[rows]))
end; sum([x.k for x in f]))
n9(gs::VS, group::VS, hour::VI, conc::CM) = (f = map(gs) do g
    rows = (group .== g) .& .!ismissing.(conc)
    fitdecay(hour[rows], collect(skipmissing(conc[rows])))
end; sum([x.k for x in f]))
const T4 = (VS, VS, VI, CM)
for (f, t) in ((n1, T4), (n2, T4), (n3, T4), (n4, T4), (n5, T4), (n6, (VS, VS, VI, VF)), (n7, (VS, VS, VI, VF)), (n8, T4), (n9, T4))
    r = fully_typed(f, t)
    println("== ", f, "  ", isfullytyped(r) ? "ok" : "refused")
    isfullytyped(r) || println(first(split(sprint(show, MIME"text/plain"(), r), "\n  settled at"), 900))
end
