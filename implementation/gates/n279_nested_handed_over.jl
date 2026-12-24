# n279 (E-981, finding 759; compiler, `recursion_by_definitions`): a call of a function of Base inside a function handed to the same function
# is no recursion by facts: `map(x -> map(g, x), xs)` infers its element type, whichever of the two calls is inferred first. Plain code keeps
# Julia's limit. Fails on julia 308e704cce.
module M; Base.Experimental.@compiler_options facts=true
each(f, xs) = map(x -> f(x), xs)
end
module P; each(f, xs) = map(x -> f(x), xs); end
const V = Vector{Float64}; const VV = Vector{V}
CASES = [
  :map => (:(map(x -> x - w, v)), :(map(v -> sum(inner(v, 1.0)), vs)), V),
  :map2 => (:(map((x, y) -> x - y * w, v, v)), :(map((v, u) -> sum(inner(v, 1.0)), vs, vs)), V),
  :mapreduce => (:(mapreduce(x -> x - w, +, v)), :(mapreduce(v -> inner(v, 1.0), +, vs)), Float64),
  :filter => (:(filter(x -> x > w, v)), :(filter(v -> length(inner(v, 1.0)) > 0, vs)), VV),
  :sum => (:(sum(x -> x - w, v; init = 0.0)), :(sum(v -> inner(v, 1.0), vs; init = 0.0)), Float64),
  :any => (:(any(x -> x > w, v)), :(any(v -> inner(v, 1.0), vs)), Bool),
  :broadcast => (:((x -> x - w).(v)), :((v -> sum(inner(v, 1.0))).(vs)), V),
  :foldl => (:(foldl((a, x) -> a + x * w, v; init = 0.0)), :(foldl((a, v) -> a + inner(v, 1.0), vs; init = 0.0)), Float64),
  :accumulate => (:(accumulate((a, x) -> a + x * w, v; init = 0.0)), :(accumulate((a, v) -> a + sum(inner(v, 1.0)), vs; init = 0.0)), V),
  :findall => (:(findall(x -> x > w, v)), :(findall(v -> length(inner(v, 1.0)) > 0, vs)), Vector{Int}),
  :wrapper => (:(each(x -> x - w, v)), :(each(v -> sum(inner(v, 1.0)), vs)), V),
  :three => (:(map(x -> sum(map(y -> y * x - w, v)), v)), :(map(v -> sum(inner(v, 1.0)), vs)), V),
]
K = 0
function pair(m, a, b)
    global K += 1; local i = Symbol(:inner, K); local o = Symbol(:outer, K); sub(e) = e isa Expr ? Expr(e.head, map(sub, e.args)...) : e === :inner ? i : e
    Core.eval(m, :($i(v, w) = $a)); Core.eval(m, :($o(vs) = $(sub(b)))); (Core.eval(m, i), Core.eval(m, o))
end
function kept(f, T)          # what the runtime's own inference keeps
    precompile(Tuple{typeof(f), T...}); ci = Base.method_instance(f, T).cache
    while ci.owner !== nothing || ci.max_world != typemax(UInt); ci = ci.next; end; ci.rettype
end
for (n, (a, b, T)) in CASES
    (_, o) = pair(M, a, b); r = Base.invokelatest(kept, o, (VV,))
    (i, o) = pair(M, a, b); Base.invokelatest(kept, i, (V, Float64)); r2 = Base.invokelatest(kept, o, (VV,))
    @assert r === T && r2 === T "$n: $r asked first, $r2 after the inner call; $T expected"
end
(_, o) = pair(P, CASES[1][2][1:2]...); r = Base.invokelatest(kept, o, (VV,))
@assert r === Vector "plain code: $r; v1.13.2 gives Vector"
println("n279 nested functions handed over: OK")
