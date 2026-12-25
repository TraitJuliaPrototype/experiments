# n282 (E-981; facts §2): the rule of n279 leaves plain code as v1.13.2 has it. Each function below was inferred by v1.13.2, asked first in the session
# (it passes on v1.13.2 too): `Vector` where Julia takes a `map` inside a `map` for a recursion.
module P
each(f, xs) = map(x -> f(x), xs)
inner(v) = (s = v[1]; map(x -> x - s, v)); outer(vs) = map(v -> sum(inner(v)), vs)
outer2(vs) = each(v -> (s = v[1]; sum(each(x -> x + s, v))), vs)
grow(x) = x isa Vector{Vector{Vector{Int}}} ? x : grow([x])
cum(vs) = accumulate((a, v) -> a + sum(accumulate((b, x) -> b + x * v[1], v; init = 0.0)), vs; init = 0.0)
fnd(vs) = findall(v -> length(findall(x -> x > v[1], v)) > 0, vs)
cps(g, n) = n == 0 ? g(1) : cps(x -> g(x + 1), n - 1) + cps(x -> g(x + 2), n - 1)
end
kept(f, T) = (precompile(Tuple{typeof(f), T...}); ci = Base.method_instance(f, T).cache; while ci.owner !== nothing || ci.max_world != typemax(UInt); ci = ci.next; end; ci.rettype)
VV = Vector{Vector{Float64}}
got = [kept(P.outer, (VV,)), kept(P.outer2, (VV,)), kept(P.grow, (Int,)), kept(P.cum, (VV,)), kept(P.fnd, (VV,)), kept(P.cps, (typeof(sin), Int))]
want = [Vector, Vector, Vector{Vector{Vector{Int}}}, Any, Vector, Any]
@assert got == want "$got; v1.13.2: $want"
println("n282 plain code's recursions: OK")
