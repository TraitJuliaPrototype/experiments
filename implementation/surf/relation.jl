# relation.jl: finding 739 with Julia's hook at `map` and `collect_similar`: every recursion of them allowed (a probe, no repair:
# a relation that is always true does not end on types that grow)
center(v) = map(x -> x - v[1], v)
centers(vs) = map(v -> sum(center(v)), vs)
center2(v) = map(x -> x - v[1], v)
centers2(vs) = map(v -> sum(center2(v)), vs)
V = Vector{Vector{Float64}}
println("as it is       ", only(Base.return_types(centers, (V,))))
for f in (map, Base.collect_similar), m in methods(f); m.recursion_relation = (a...) -> true; end
println("with the hook  ", only(Base.return_types(centers2, (V,))))
