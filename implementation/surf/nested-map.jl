# nested-map.jl: finding 739: a function handed to a higher-order function that calls the same one inside: what is inferred
center(v) = map(x -> x - v[1], v)
centers(vs) = map(v -> sum(center(v)), vs)                  # map in map, two functions
centersc(vs) = [sum(center(v)) for v in vs]                 # the comprehension
deep(vs) = map(v -> sum(map(x -> sum(map(abs, [x])), v)), vs) # three
sums(vs) = sum(v -> sum(abs, v), vs)
anys(vs) = any(v -> any(iszero, v), vs)
sorts(vs) = sort(vs; by = v -> sort(v; by = abs)[1])
filters(vs) = filter(v -> isempty(filter(iszero, v)), vs)
reduces(vs) = mapreduce(v -> mapreduce(abs, +, v), +, vs)
ntuples(x) = ntuple(i -> sum(ntuple(j -> x * j, 3)), 2)
broadcasts(vs) = (v -> sum(v .+ 1)).(vs)
extremas(vs) = maximum(v -> maximum(abs, v), vs)
finds(vs) = findfirst(v -> findfirst(iszero, v) === nothing, vs)
struct Tree; x::Int; kids::Vector{Tree}; end
total(t::Tree) = t.x + sum(map(total, t.kids))              # a real recursion: the same function
const V = Vector{Vector{Float64}}
for f in (centers, centersc, deep, sums, anys, sorts, filters, reduces, ntuples, broadcasts, extremas, finds)
    println(rpad(f, 12), only(Base.return_types(f, (f === ntuples ? Float64 : V,))))
end
println(rpad("total", 12), only(Base.return_types(total, (Tree,))))
