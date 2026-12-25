# n280 (E-981, finding 759; compiler, `MAX_FRAMES_PASSED_OVER`): inference by facts ends, in time and in few instances, on functions that call themselves
# with functions or types that grow, one after another and as a tree: each hands itself on with k functions that wrap the last one (`cps`), or that
# hold a value that grows (`held`). A rule that takes each other definition for no recursion takes k! inferences there. Limits are ten times what was measured.
module M; Base.Experimental.@compiler_options facts=true
const STOP = Ref(false); a(x) = x + 1
wrap(g) = STOP[] ? 1 : wrap(x -> g(x))
gen(itr) = STOP[] ? 1 : gen(Base.Generator(a, itr))
alt1(g) = STOP[] ? 1 : alt2(x -> g(x)); alt2(g) = STOP[] ? 2 : alt1(x -> g(x) + 1)
mut1(g, n) = STOP[] ? 1 : sum(i -> mut2(x -> g(x) + i, i), 1:n); mut2(g, n) = STOP[] ? 2 : sum(i -> mut1(x -> g(x) * i, i), 1:n)
comp(g) = STOP[] ? 1 : comp(g ∘ a); tup(t) = STOP[] ? 1 : tup((x -> x + length(t), t...)); typ(T) = STOP[] ? 1 : typ(Vector{T})
two(g, h) = STOP[] ? 1 : two(x -> h(x), x -> g(x)); nest(f, x) = STOP[] ? 1 : nest(y -> f((y, x)), (x, f))
mapmap(g, xs) = STOP[] ? sum(g, xs) : sum(x -> mapmap(y -> g(y) + x, xs), xs)
for k in (6, 8)
    @eval $(Symbol(:cps, k))(g, n) = n == 0 ? g(1) : $(Expr(:call, :+, 0, [:($(Symbol(:cps, k))(x -> g(x + $i), n - 1)) for i in 1:k]...))
end
@eval held5(g, x, n) = n == 0 ? 1 : $(Expr(:call, :+, 0, [:(held5(() -> (x, $i), (x,), n - 1)) for i in 1:5]...))
end
A = typeof(M.a); precompile(M.a, (Int,))
for (f, T, s, most) in Any[(M.wrap, (A,), 5, 20), (M.gen, (Vector{Int},), 5, 20), (M.alt1, (A,), 5, 20), (M.mut1, (A, Int), 10, 40), (M.comp, (A,), 5, 20), (M.tup, (Tuple{},), 5, 20),
        (M.typ, (Type{Int},), 5, 20), (M.two, (A, A), 5, 20), (M.nest, (A, Int), 5, 20), (M.mapmap, (A, Vector{Int}), 10, 40), (M.cps6, (A, Int), 5, 100), (M.cps8, (A, Int), 5, 150), (M.held5, (A, Int, Int), 20, 2000)]
    t = @elapsed precompile(Tuple{Core.Typeof(f), T...}); n = sum(m -> count(!isnothing, Base.specializations(m)), methods(f))
    println(rpad(nameof(f), 8), round(t; digits = 2), " s, ", n, " instances"); @assert t < s && n <= most "$f: $t s, $n instances; at most $s s and $most"
end
println("n280 chains end: OK")
