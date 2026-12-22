# m424 (E-794): what plain code pays. (1) A dynamic application of plain types; (2) inference of code that applies
# plain types, each function new; (3) for reference, a dynamic application at a bound that names a set. Minimum of the
# rounds, one line.
using TraitWorld
@trait Q
struct HT end
@implement Q HT
struct Foo{T<:Q} end
struct Pl{T<:Real} end
struct P2{A,B<:AbstractVector{A}} end
b(x) = Base.inferencebarrier(x)
app(n, F, ps...) = (F = b(F); s = 0; for _ in 1:n; s += F{map(b, ps)...} === nothing; end; s)
one(n, F, p) = (F = b(F); p = b(p); s = 0; for _ in 1:n; s += F{p} === nothing; end; s)
two(n, F, p, q) = (F = b(F); p = b(p); q = b(q); s = 0; for _ in 1:n; s += F{p,q} === nothing; end; s)
best(f, k) = minimum((f(); @elapsed f()) for _ in 1:k)
const N = 200_000
ns(f) = round(1e9 * best(f, 15) / N, digits = 1)
r = ["Vector" => ns(() -> one(N, Vector, Int)), "Pl" => ns(() -> one(N, Pl, Int)), "Dict" => ns(() -> two(N, Dict, Int, String)), "P2" => ns(() -> two(N, P2, Int, Vector{Int})), "set bound" => ns(() -> one(N, Foo, HT))]
gen(i, k) = "function g$(i)_$k(x::T, y::S) where {T,S}\n" * join(("  a$j = Dict{T,Vector{S}}(); b$j = Pl{Int}(); c$j = P2{T,Vector{T}}; d$j = Tuple{T,S,Val{$j}}; e$j = Union{T,Nothing}" for j in 1:20), "\n") * "\n  (a1, b2, c3, d4, e5)\nend"
round_(k) = (for i in 1:20; include_string(Main, gen(i, k)); end; @elapsed for i in 1:20; Base.invokelatest(Base.return_types, getglobal(Main, Symbol("g$(i)_$k")), (Int, String)); end)
ts = [Base.invokelatest(round_, k) for k in 1:12]
println(join(("$k $v ns" for (k, v) in r), ", "), "; inference of 20 functions: min ", round(1000 * minimum(ts[2:end]), digits = 2), " ms, median ", round(1000 * sort(ts[2:end])[6], digits = 2), " ms")
