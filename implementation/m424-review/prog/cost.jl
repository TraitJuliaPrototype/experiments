# m424-review (E-817): what plain code pays, on types and constants larger than the builder's. No set is declared.   cost.jl
b(x) = Base.inferencebarrier(x)
struct P{A,B} end
deep(n) = (T = Int; for _ in 1:n; T = P{T,T}; end; T)
mint(f, n = 7) = minimum(@elapsed(f()) for _ in 1:n)
loop(W, T, n) = (r = nothing; for _ in 1:n; r = b(W){b(T)}; end; r)
ns(W, T; n = 20000) = (loop(W, T, 10); round(mint(() -> loop(W, T, n)) / n * 1e9, digits = 1))
nt(k) = NamedTuple{ntuple(i -> Symbol(:a, i), k), Tuple{ntuple(i -> isodd(i) ? Vector{Int} : Dict{Int,String}, k)...}}
println("application at run time, ns each (Vector{T} is an alias, its result is walked; Set{T} is a wrapper):")
for (n, T) in ("Int" => Int, "Dict{Int,Vector{String}}" => Dict{Int,Vector{String}}, "NamedTuple of 20" => nt(20), "NamedTuple of 200" => nt(200))
    println("  ", rpad(n, 26), " Vector ", ns(Vector, T), "  Matrix ", ns(Matrix, T), "  Set ", ns(Set, T)); flush(stdout)
end
println("  a loop a user writes, `for T in Ts; push!(out, Vector{T}(undef, 1)); end`:")
user(Ts, n) = (out = Any[]; for _ in 1:n, T in Ts; push!(out, Vector{T}(undef, 1)); end; length(out))
Ts = Any[Int, Float64, String, UInt8]; user(Ts, 1); println("  ", round(mint(() -> user(Ts, 20000)) / 80000 * 1e9, digits = 1), " ns per element"); flush(stdout)
println("types that share their parts, P{T,T} nested n deep (2^n paths, n types):")
@noinline h(@nospecialize(T), x) = x + 1
for n in (10, 16, 20, 22, 24)
    T = deep(n); Core.apply_type(Vector, T)
    t = mint(() -> (global SINK = loop(Vector, T, 1)), 3)
    g = Core.eval(Main, :(() -> h($(QuoteNode(T)), 1))); c = @elapsed Base.return_types(g, ())
    println("  n = ", n, ": Vector{T} ", round(t * 1e6, digits = 1), " us; inference of h(T, 1) ", round(c * 1e3, digits = 2), " ms"); flush(stdout)
end
println("constants as arguments of calls evaluated while compiling:")
@noinline pick(t, i) = i + 1
function consts(name, v)
    @eval Main const $name = $v
    g = Core.eval(Main, :(() -> $(Expr(:tuple, [:(pick($name, $i)) for i in 1:100]...))))
    Base.return_types(pick, (typeof(v), Int)); round(@elapsed(Base.return_types(g, ())) * 1e3, digits = 2)
end
consts(:W0, (1, "a"))
struct Node; l::Any; r::Any; end
tree(d) = d == 0 ? "x" : Node(tree(d - 1), tree(d - 1))
wide(k) = Core.svec((Core.svec(("s$i$j" for j in 1:k)...) for i in 1:k)...)
wide3(k) = Core.svec((wide(k) for i in 1:k)...)
for (n, v) in (:W1 => (1, "b"), :W2 => ntuple(i -> "s$i", 200), :W3 => wide(30), :W4 => wide(100), :W5 => wide3(50), :W6 => tree(16))
    println("  ", n, " ", first(summary(v), 40), ": 100 calls inferred in ", consts(n, v), " ms"); flush(stdout)
end
