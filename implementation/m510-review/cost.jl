# m510-review: the cost of the entry's own question (`jl_instance_holds`), and of plain tests.   cost.jl
using TraitWorld
@trait Q; @trait R; @trait PB{E<:R}; struct HT end; @implement R HT; @implement PB{T} Vector{T} where {T}; @implement Q HT; @implement Q Matrix{T} where {T<:R}
const TS = Any[Vector{HT}, PB, Matrix{HT}, Q, HT, Vector{Int}, AbstractVector]
ns(f, n) = (f(10); minimum(@elapsed(f(n)) for _ in 1:7) / n * 1e9)
lp(i, j) = n -> (a = TS[i]; b = TS[j]; k = 0; for _ in 1:n; k += (a <: b); end; k)
for (n, i, j) in (("Vector{HT} <: PB, a set with a bounded parameter", 1, 2), ("Matrix{HT} <: Q, a family", 3, 4), ("HT <: Q", 5, 4), ("Vector{Int} <: Q, no member", 6, 4), ("Vector{Int} <: AbstractVector", 6, 7))
    println(rpad(n, 52), round(ns(lp(i, j), 200000), digits = 1), " ns")
end
g(x::PB) = 1; g(x) = 2; const VS = Any[HT[], Int[]]; d(n) = (k = 0; for i in 1:n; k += g(VS[1 + i % 2]); end; k); println(rpad("a dispatch at the set", 52), round(ns(d, 200000), digits = 1), " ns")
@noinline eq(v, x) = (k = 0; for y in v; k += y === x; end; k); const EV = Any[i % 3 == 0 ? 1 : 2.5 for i in 1:100000]; eq(EV, 1); println(rpad("=== over a Vector{Any}, plain", 52), round(1e9minimum(@elapsed(eq(EV, 1)) for _ in 1:20) / 1e5, digits = 2), " ns")
