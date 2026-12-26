# Does today's performance advice still work? Each tip of the manual's "Performance Tips" in its advised form, and the function barrier in many forms.
# Prints the least time of one call in ns; compare.jl sets the builds side by side.          julia [--compile-by-facts=all] tips.jl <out>
include("timer.jl")

# --- the function barrier: a container or a field of unknown type outside, a typed loop inside
kernel(x) = (s = zero(eltype(x)); for a in x; s += a * a; end; s)
outer(xs) = (s = 0.0; for x in xs; s += kernel(x); end; s)                    # the result goes on, its type inferred or not
outer_said(xs) = (s = 0.0; for x in xs; s += kernel(x)::Float64; end; s)      # with the result stated
outer_mut(xs) = (for x in xs; scale!(x); end; nothing)                         # nothing comes back
scale!(x) = (for i in eachindex(x); x[i] = 0.5 * x[i] + 1; end; nothing)
for n in (1, 10, 100, 1000)
    say("barrier, 10 calls, inner loop of $n", outer, Any[v(n) for _ in 1:10])
    say("barrier, result stated, inner loop of $n", outer_said, Any[v(n) for _ in 1:10])
    say("barrier, in place, inner loop of $n", outer_mut, Any[v(n) for _ in 1:10])
end
say("barrier, two types of vector, inner loop of 100", outer, Any[isodd(i) ? v(100) : Float32.(v(100)) for i in 1:10])
struct Loose; data; end
field_barrier(l) = kernel(l.data)
say("barrier at an untyped field, inner loop of 1000", field_barrier, Loose(v(1000)))
strange_twos(n) = (a = Vector{rand(Bool) ? Int64 : Float64}(undef, n); fill_twos!(a); a)       # the manual's example
fill_twos!(a) = (for i in eachindex(a); a[i] = 2; end)
say("barrier, the manual's strange_twos(1000)", strange_twos, 1000)
global untyped_data = v(1000)
from_global() = kernel(untyped_data)
say("barrier at an untyped global, inner loop of 1000", from_global)
dict_barrier(d) = kernel(d["x"])
say("barrier at a Dict{String,Any}, inner loop of 1000", dict_barrier, Dict{String,Any}("x" => v(1000), "n" => 3))
closure_barrier(d) = (a = d["a"]; g = make(a); sum_over(g, 1000))
make(a) = x -> a * x
sum_over(g, n) = (s = 0.0; for i in 1:n; s += g(i); end; s)
say("barrier that makes a closure, 1000 calls of it", closure_barrier, Dict{String,Any}("a" => 2.5))
val_barrier(n) = array3(1.0, Val(n)); array3(f, ::Val{N}) where {N} = fill(f, ntuple(d -> 3, Val(N)))
say("barrier with Val(n), n not constant", val_barrier, 2)
kw_barrier(l) = kernel_kw(l.data; p = 2.0); kernel_kw(x; p = 1.0) = (s = 0.0; for a in x; s += a * p; end; s)
say("barrier with a keyword, inner loop of 1000", kw_barrier, Loose(v(1000)))
do_barrier(l) = open_with(l.data) do x; kernel(x); end; open_with(f, x) = f(x)
say("barrier through a do block, inner loop of 1000", do_barrier, Loose(v(1000)))

# --- the other tips, in the advised form
const CG = 3.5; global TG::Float64 = 3.5
say("a constant global, 1000 reads", n -> (s = 0.0; for i in 1:n; s += CG * i; end; s), 1000)
say("a typed global, 1000 reads", n -> (s = 0.0; for i in 1:n; s += TG * i; end; s), 1000)
noted(a) = (x = a[1]::Int32; b = x + 1; b * 2)
say("a value from an untyped place, annotated", noted, Any[Int32(3), "a"])
struct Tight{T<:AbstractFloat}; a::T; b::Vector{T}; end
tight(t) = (s = zero(t.a); for x in t.b; s += t.a * x; end; s)
say("a struct with a type parameter, 1000", tight, Tight(2.0, v(1000)))
apply(f::F, x) where {F} = (s = 0.0; for a in x; s += f(a); end; s)
apply_plain(f, x) = (s = 0.0; for a in x; s += f(a); end; s)
passed(f, x) = apply_plain(f, x)                                               # only passed on: the manual's t_func
say("a function argument with a type parameter, 1000", apply, abs2, v(1000))
say("a function argument that is called, 1000", apply_plain, abs2, v(1000))
say("a function argument that is only passed on, 1000", passed, abs2, v(1000))
abmult(r::Int) = (r < 0 && (r = -r); f = let r = r; x -> x * r; end; f)
say("a captured variable in let, made and called", r -> abmult(r)(3), 4)
norm1(x::Vector) = sqrt(sum(abs2, x)); norm1(x::Matrix) = maximum(sum(abs, x; dims = 1))
say("one function in several methods", norm1, v(1000))
pos(x) = x < 0 ? zero(x) : x
say("a type-stable function, map over 1000", x -> map(pos, x), v(1000))
unstable_init(n) = (x = 1.0; for i in 1:n; x /= 1.5 + i; end; x)
say("a variable of one type, 1000", unstable_init, 1000)
fused!(y, x) = (@. y = 3x^2 + 4x + 7x^3; nothing)
say("fused broadcast in place, 1000", fused!, v(1000), v(1000))
fview(x) = sum(@view x[2:end-1])
say("a view, 1000", fview, v(1000))
inner(x, y) = (s = zero(eltype(x)); @inbounds @simd for i in eachindex(x, y); s += x[i] * y[i]; end; s)
say("@inbounds @simd, 1000", inner, v(1000), v(1000))
colsum(x) = (s = 0.0; for j in axes(x, 2), i in axes(x, 1); s += x[i, j]; end; s)
say("columns first, 100 by 100", colsum, reshape(v(10000), 100, 100))
say("sum(f, x), 1000", x -> sum(abs2, x), v(1000))
say("sort by a key, 1000", x -> sort(x; by = abs), v(1000))
say("a comprehension with a filter, 1000", x -> [2a for a in x if a > 0], v(1000))
say("enumerate and zip over typed vectors, 1000", (x, y) -> (s = 0.0; for (i, (a, b)) in enumerate(zip(x, y)); s += i * a * b; end; s), v(1000), v(1000))
say("a typed Dict, 1000 counts", x -> (d = Dict{Int,Int}(); for a in x; k = round(Int, 10a); d[k] = get(d, k, 0) + 1; end; d), v(1000))
say("print with several arguments", io -> (print(io, 1, " ", 2.5, "\n"); take!(io)), IOBuffer())
small_union(x) = (s = 0.0; for a in x; a === missing || (s += a); end; s)
say("a small union, 1000", small_union, Union{Missing,Float64}[i % 7 == 0 ? missing : sin(i) for i in 1:1000])
abstract type Sh end; struct Ci <: Sh; r::Float64; end; struct Sq <: Sh; a::Float64; end
area(s::Ci) = 3.14 * s.r^2; area(s::Sq) = s.a^2; areas(x) = (s = 0.0; for a in x; s += area(a); end; s)
say("dispatch over a concrete vector, 1000", areas, [Ci(i) for i in 1.0:1000.0])
say("(dispatch over an abstract vector, 1000: advised against)", areas, Sh[isodd(i) ? Ci(i) : Sq(i) for i in 1:1000])
close(OUT)
