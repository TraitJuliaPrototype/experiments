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
const SINK, HEAD, P, R = Ref{Any}(), Ref{Any}(), Ref{Any}(), Ref{Any}()   # read again at each turn: nothing is hoisted
one(n, F, p) = (HEAD[] = F; P[] = p; for _ in 1:n; SINK[] = HEAD[]{P[]}; end)
two(n, F, p, q) = (HEAD[] = F; P[] = p; R[] = q; for _ in 1:n; SINK[] = HEAD[]{P[],R[]}; end)
best(f, k) = minimum((f(); @elapsed f()) for _ in 1:k)
const N = 200_000
ns(f) = round(1e9 * best(f, 15) / N, digits = 1)
r = ["Vector" => ns(() -> one(N, Vector, Int)), "Pl" => ns(() -> one(N, Pl, Int)), "Dict" => ns(() -> two(N, Dict, Int, String)), "P2" => ns(() -> two(N, P2, Int, Vector{Int})), "set bound" => ns(() -> one(N, Foo, HT))]
gen(i, k) = "function g$(i)_$k(x::T, y::S) where {T,S}\n" * join(("  a$j = Dict{T,Vector{S}}(); b$j = Pl{Int}(); c$j = P2{T,Vector{T}}; d$j = Tuple{T,S,Val{$j}}; e$j = Union{T,Nothing}" for j in 1:20), "\n") * "\n  (a1, b2, c3, d4, e5)\nend"
round_(k) = (for i in 1:20; include_string(Main, gen(i, k)); end; @timed for i in 1:20; Base.invokelatest(Base.return_types, Base.invokelatest(getglobal, Main, Symbol("g$(i)_$k")), (Int, String)); end)
ts = [Base.invokelatest(round_, k) for k in 1:12]
ta = ts[2:end]; ts = [t.time for t in ta]; println(join(("$k $v ns" for (k, v) in r), ", "), "; inference of 20 functions: min ", round(1000 * minimum(ts), digits = 2), " ms, median ", round(1000 * sort(ts)[6], digits = 2), " ms, without collection median ", round(1000 * sort([t.time - t.gctime for t in ta])[6], digits = 2), " ms, allocated ", round(sort([t.bytes for t in ta])[6] / 2^20, digits = 2), " MB")
