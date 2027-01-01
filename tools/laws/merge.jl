# What the runs of one deep run found together: merge.jl <dir of records> . The rules of expected.jl are applied afresh. See README.md.
using Serialization, Random
foreach(f -> include(joinpath(@__DIR__, f)), ("gen.jl", "laws.jl", "reduce.jl", "expected.jl"))
const SAYS = Dict(r.id => r.says for r in vcat(RULES, PLAINS))
const R = [deserialize(joinpath(ARGS[1], f)) for f in sort(readdir(ARGS[1])) if endswith(f, ".rec")]; isempty(R) && error("no record in $(ARGS[1])")
println("$(length(R)) runs, seeds $(join(sort([r.SEED for r in R]), " ")): $(sum(r.worlds for r in R)) worlds, $(sum(r.asked for r in R)) questions, $(round(Int, sum(r.seconds for r in R))) s of runs side by side")
println(rpad("law", 14), lpad("worlds", 8), lpad("times", 9), lpad("made small", 12), lpad("plain's", 8), lpad("ours", 6), lpad("neither", 8), "  what it says")
for l in sort!(collect(union((keys(r.laws) for r in R)...))); x = [r.laws[l] for r in R if haskey(r.laws, l)]; k = sum(y[4] for y in x); println(rpad(l, 14), lpad(sum(y[1] for y in x), 8), lpad(sum(y[2] for y in x), 9), lpad(sum(k), 12), lpad(k[1], 8), lpad(k[2], 6), lpad(k[3], 8), "  ", x[1][5]); end
G = Dict{String,Vector{Any}}(); for r in R, g in r.groups
    id = g.id == "session" ? g.id : g.plain ? "plain " * classify(g.case, g.ans, PLAINS) : classify(g.case, g.ans, RULES, r.stands); push!(get!(G, get(r.stands, id, true) ? id : "", []), (r.SEED, g)); end
title(id) = id == "" ? "NEW" : id == "session" ? "depends on what the session did before" : startswith(id, "plain ") && !haskey(SAYS, id) ? "plain Julia's, " * (id == "plain " ? "no rule named" : id[7:end] * ": " * SAYS[id[7:end]]) : id * ": " * SAYS[id]
for (id, v) in sort!(collect(G); by = first)
    P = Dict{String,Vector{Any}}(); for x in v; push!(get!(P, x[2].text, []), x); end; laws = Dict{String,Int}(); for (_, g) in v; laws[g.law] = get(laws, g.law, 0) + length(g.worlds); end
    println("\n", "="^100, "\n", title(id), "\n   ", length(P), " smallest programs, from ", sum(x -> length(x[2].worlds), v), " violations, in ", length(unique(first.(v))), " of ", length(R), " runs; by law: ", join(("$k $n" for (k, n) in sort!(collect(laws); by = x -> -x[2])), ", "))
    q = sort!(collect(values(P)); by = x -> (x[1][2].size, x[1][2].text)); for x in (id in ("", "session", "plain ") ? q : first(q, 2)); println("-- ", x[1][2].law, "   seed ", join(("$s world $(join(unique(g.worlds), ","))" for (s, g) in first(x, 4)), "; seed ")); print(x[1][2].text); end
end
println(); for id in sort!(collect(keys(R[1].stands))); println("finding $id: ", state(id, R[1].stands[id])); end; back = count(id -> get(R[1].stands, id, false), REPAIRED)
n = haskey(G, "") ? length(unique(x[2].text for x in G[""])) : 0; println(n == 0 ? "no new violation" : "$n NEW smallest programs"); exit(n + back == 0 ? 0 : 1)
