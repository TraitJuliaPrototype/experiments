# FT-A1: statediff between the walk in full (A, move 1's shadow mode: the present walk's updates on top of the state by
# "could join") and the switch (B), after the same load. The direction that matters: a fast path set in B that A clears,
# an interference A has and B lacks (listed; harm.jl asks whether each fast path is wrong). The other direction is what
# "could join" costs: fast paths B clears that A keeps, interferences B has that A lacks (counted).
#     julia cmp.jl <dump A> <dump B> [list]
rd(f) = Dict(begin p = split(l, '\t'); p[1] => (parse(Int, p[2]), Set(filter(!isempty, split(get(p, 3, ""), " | ")))) end for l in eachline(f))
function main(A, B, lst)
fp_bad = String[]; itf_bad = String[]; fp_cost = 0; itf_cost = 0; only = 0
for (k, (sa, ia)) in A
    haskey(B, k) || (only += 1; continue)
    sb, ib = B[k]
    (sb & 2 != 0 && sa & 2 == 0) && push!(fp_bad, k)
    (sa & 2 != 0 && sb & 2 == 0) && (fp_cost += 1)
    for x in ia; x in ib || push!(itf_bad, string(k, "  lacks  ", x)); end
    itf_cost += count(x -> !(x in ia), ib)
end
println("methods ", length(A), " / ", length(B), " (in A only ", only, ") | fast paths set in B, cleared in A: ", length(fp_bad),
        " | interferences in A missing in B: ", length(itf_bad), " | cost: fast paths cleared in B only ", fp_cost,
        ", interferences in B only ", itf_cost)
    if lst
    foreach(x -> println("  stale fast path: ", x), fp_bad)
    foreach(x -> println("  missing interference: ", x), itf_bad)
end
end
main(rd(ARGS[1]), rd(ARGS[2]), get(ARGS, 3, "") == "list")
