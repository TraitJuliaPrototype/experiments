# Sorting a column with gaps: 10^6 cells, ms, the least of 7; beside the union, and right against it in every form.      julia sort.jl
using Base: Option
using Random; Random.seed!(1)
const n = 10^6
u = Union{Missing,Float64}[i % 7 == 0 ? missing : randn() for i in 1:n]; v = convert(Vector{Option{Float64}}, u)
best(f) = round(1000 * minimum(@elapsed(f()) for _ in 1:7); sigdigits = 3)
for (name, f) in ("sort" => sort, "sort, rev" => x -> sort(x; rev = true), "sortperm" => sortperm, "sort!, a copy" => x -> sort!(copy(x))); f(u); f(v); println("SORT\t", name, "\tunion ", best(() -> f(u)), "\tOption ", best(() -> f(v))); end
same(a, b) = isequal(coalesce.(a, missing), b)
for T in (Float64, Int, String, Bool, Char), m in (0, 1, 2, 5, 30, 300, 3000), g in (0, 3)
    w = Union{Missing,T}[g > 0 && rand(1:g) == 1 ? missing : T === String ? string(rand(1:50)) : T === Float64 ? rand((NaN, -0.0, 0.0, randn(), randn())) : T === Int ? rand(-50:50) : rand(T) for _ in 1:m]; o = convert(Vector{Option{T}}, w)
    for r in (false, true)
        same(sort(o; rev = r), sort(w; rev = r)) && sortperm(o; rev = r) == sortperm(w; rev = r) && same(sort(view(o, 1:2:m); rev = r), sort(view(w, 1:2:m); rev = r)) && same(partialsort!(copy(o), 1:min(m, 3); rev = r), partialsort!(copy(w), 1:min(m, 3); rev = r)) || error("$T $m $g $r")
        same(sort(o; by = x -> coalesce(x, T === String ? "9" : zero(T === Char ? Int : T)) |> string, rev = r), sort(w; by = x -> coalesce(x, T === String ? "9" : zero(T === Char ? Int : T)) |> string, rev = r)) || error("by $T $m")
    end
end
println("SORT\tthe same order as the union, in every case")
