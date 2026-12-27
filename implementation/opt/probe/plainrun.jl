# Plain code that uses no `Option`, at the operations that have a method or a test more: the least time of each case over 15 runs, in ns an element.      julia plainrun.jl
using Random
Random.seed!(1)
const n = 10^6
const u = Union{Missing,Float64}[i % 7 == 0 ? missing : rand() for i in 1:n]
const a = Any[i % 7 == 0 ? missing : i % 2 == 0 ? i : Float64(i) for i in 1:n]
const c = Any[i % 2 == 0 ? i : Float64(i) for i in 1:n]
const m = Any[i % 3 == 0 ? :a : i % 3 == 1 ? "a" : i for i in 1:n]
const f = rand(n); const s = [string(rand(1:1000)) for _ in 1:n]
const x9 = Ref{Any}(9)
struct P; a::Int; b::Float32; c::Any; end
const ps = [P(i, i, i) for i in 1:1000]
cases = [
 "sum(skipmissing), union" => () -> sum(skipmissing(u)), "count(ismissing), union" => () -> count(ismissing, u), "count(ismissing), Any" => () -> count(ismissing, a),
 "==, Any beside Any" => () -> count(x -> x == x9[], a |> skipmissing), "==, mixed kinds" => () -> count(x -> x == x9[], m), "==, a known type beside Any" => () -> count(x -> :a == x, m), "isequal, Any" => () -> count(x -> isequal(x, x9[]), a),
 "<, Any beside Int" => () -> count(x -> x < 9, c), "<=, Any beside Any" => () -> count(x -> x <= x9[], c), "sort, Any" => () -> sort(c), "sort, Float64" => () -> sort(f), "sort, union" => () -> sort(u; lt = isless),
 "coalesce.(union, 0)" => () -> coalesce.(u, 0.0), "union .> 0.5" => () -> u .> 0.5, "unique, String" => () -> unique(s), "Dict{Any,Int}" => () -> (d = Dict{Any,Int}(); for x in m; d[x] = get(d, x, 0) + 1; end; d),
 "in, Any" => () -> 0.1 in c, "convert to a union" => () -> convert(Vector{Union{Missing,Float64}}, f), "printing 1000 structs (a struct)" => () -> sprint(show, ps)]
for (name, g) in cases
    g(); t = minimum(@elapsed(g()) for _ in 1:15)
    println("CASE\t", name, "\t", round(1e9 * t / (startswith(name, "printing") ? 1000 : n); sigdigits = 3))
end
