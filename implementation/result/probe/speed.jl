# The brief's three: `describe` of a table, `solve`, a loop over boxed members; and what one test costs where a result is not proved.  The least of many runs, ns (or µs) each.
using TraitWorld, TraitTables, TraitDifferentialEquations, Statistics
module Sh
using TraitWorld
@trait_module
export Shp, Sq, Ci, Hl, total, known, held
@trait Shp begin; ar(x::Shp)::Float64; end
struct Sq; a::Float64; end; ar(s::Sq) = s.a * s.a
struct Ci; r::Float64; end; ar(c::Ci) = 3.14 * c.r * c.r
struct Hl; x::Any; end; ar(h::Hl) = h.x::Float64          # proved, by the method's own assertion
@implement Shp Sq
@implement Shp Ci
@implement Shp Hl
@trait Pk{T} begin; pk(x::Pk{T}, i::Int)::T; end
struct Bg{T}; v::Vector{Any}; end; pk(b::Bg, i::Int) = b.v[i]      # not proved
@implement Pk{T} Bg{T} where {T}
total(v::Vector{Shp}) = (s = 0.0; for x in v; s += ar(x); end; s)
known(v) = (s = 0.0; for x in v; s += ar(x); end; s)
held(b) = (s = 0.0; for i in 1:length(b.v); s += pk(b, i); end; s)
heldread(b) = (s = 0.0; for i in 1:length(b.v); s += b.v[i]::Float64; end; s)
end
using .Sh
best(f, n = 15) = (f(); minimum(@elapsed(f()) for _ in 1:n))

const N = 10^5
t = Table("group" => [string('a' + i % 7) for i in 1:N], "hour" => [i % 24 for i in 1:N], "conc" => [rand() for i in 1:N])
decay!(du, u, p, t) = (@. du = -p * u; nothing)
pr = ODEProblem(decay!, collect(1.0:8.0), (0.0, 24.0), collect(0.1:0.1:0.8))
b = Shp[iseven(i) ? Sq(i) : Ci(i) for i in 1:N]; k = [Sq(i) for i in 1:N]; h = [Hl(Float64(i)) for i in 1:N]; g = Sh.Bg{Float64}(Any[Float64(i) for i in 1:N])
first_ = (@elapsed(describe(t)), @elapsed(solve(pr, Tsit5())))
for (n, f, u) in (("describe, $N rows, µs", () -> describe(t), 1e6), ("solve, 8 states, µs", () -> solve(pr, Tsit5()), 1e6), ("a loop over boxed members, ns each", () -> Sh.total(b), 1e9 / N),
                  ("a loop over one known member, ns each", () -> Sh.known(k), 1e9 / N), ("a loop, a field of type Any asserted in the method, ns each", () -> Sh.known(h), 1e9 / N),
                  ("a loop, a result not proved, ns each", () -> Sh.held(g), 1e9 / N), ("the same read and assertion written by hand, ns each", () -> Sh.heldread(g), 1e9 / N))
    println("CASE\t", n, "\t", round(u * best(f, startswith(n, "solve") ? 2000 : 30); sigdigits = 4))
end
println("CASE\tfirst describe, s\t", round(first_[1]; digits = 3)); println("CASE\tfirst solve, s\t", round(first_[2]; digits = 3))
