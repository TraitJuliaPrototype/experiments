# plain code, no library: `map` over groups with a function that itself uses `map` (Statistics' `cov` does): the element type
using Statistics
const VI = Vector{Int}; const VF = Vector{Float64}; const VS = Vector{String}
c1(gs::VS, h::VI, c::VF) = map(g -> cov(h, c), gs)
c2(gs::VS, h::VI, c::VF) = [cov(h, c) for g in gs]
c3(gs::VS, c::VF) = map(g -> sum(map(x -> x - 1, c)), gs)
c4(gs::VS, c::VF) = [sum(map(x -> x - 1, c)) for g in gs]
println(VERSION, " ", Base.GIT_VERSION_INFO.commit_short)
for (f, t...) in ((c1, VS, VI, VF), (c2, VS, VI, VF), (c3, VS, VF), (c4, VS, VF))
    println(f, "  ", Base.promote_op(f, t...))
end
