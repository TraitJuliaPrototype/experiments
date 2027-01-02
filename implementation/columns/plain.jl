# The judge: v1.13.2's own functions (`sort`, `sortperm`, `unique`, `extrema`, Statistics' `mean`), and where it has none the same loops written with no type.
const PLAIN = true
include("data.jl")
module G
import Statistics
sorted(v) = sort(v); order(v) = sortperm(v); topk(v, k) = partialsort(v, 1:min(k, length(v)); rev = true); extent(v) = extrema(v); distinct(v) = unique(v); mean(v) = Statistics.mean(v)
function ranks(v); p = sortperm(v); r = zeros(Int, length(v)); for k in eachindex(p); r[p[k]] = k > 1 && isequal(v[p[k]], v[p[k-1]]) ? r[p[k-1]] : k; end; r; end
locate(v, x) = (i = searchsortedfirst(v, x); i <= length(v) && isequal(v[i], x) ? i : nothing)
function counts(v); n = Dict(); for x in v; n[x] = get(n, x, 0) + 1; end; n; end
struct Grouping; keys; rows; end
function grouped(v); r = Dict(); for (i, k) in enumerate(v); push!(get!(() -> Int[], r, k), i); end; Grouping(unique(v), r); end
bykey(ks, vs) = Dict(k => vs[i] for (k, i) in grouped(ks).rows)
innerjoin(a, b) = [(i, j) for i in eachindex(a) for j in eachindex(b) if isequal(a[i], b[j])]
end
for (n, v) in COLUMNS, f in CALLS
    println("J\t$n\t$f\t", outcome(call(G, f, v)...))
end
