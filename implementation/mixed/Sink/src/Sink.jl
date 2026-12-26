# A package as people write them, that takes functions, values and types of the session. No annotations beyond the usual.
module Sink
export Shape, area, Square
abstract type Shape end
area(::Shape) = 0.0
struct Square <: Shape; a::Float64; end
area(s::Square) = s.a^2
abstract type Part end                                                                    # an open function with no method of the package: the session's two are all
function weight end
weigh(v::Vector{Part}) = (s = 0.0; for x in v; s += weight(x); end; s)
total(v::Vector{Shape}) = (s = 0.0; for x in v; s += area(x); end; s)                    # the package's open function at a set
euler(f, u, dt, n) = (t = 0.0; for _ in 1:n; u = u + dt * f(u, t); t += dt; end; u)      # specialized on f
function euler_vec(f, u, dt, n)                                                           # a vector out of place, with an error norm
    e = 0.0
    for i in 1:n; k = f(u, i * dt); u = u .+ dt .* k; e = max(e, maximum(abs, k)); end
    return sum(u) + e
end
function euler!(f!, u, dt, n)                                                             # in place: the function's result is not used
    k = similar(u)
    for i in 1:n; f!(k, u, i * dt); for j in eachindex(u); u[j] += dt * k[j]; end; end
    return sum(u)
end
struct AnyProb; f; u0; end                                                                # fields without a type
struct FunProb; f::Function; u0::Float64; end
run(p, n) = (u = p.u0; dt = 0.001; for i in 1:n; u = u + dt * p.f(u, i * dt); end; u)     # the function called through its field
run_barrier(p, n) = euler(p.f, p.u0, 0.001, n)                                            # the same behind a function barrier
callbacks(fs::Vector{Function}, u, n) = (for i in 1:n, f in fs; u = f(u, 0.0); end; u)
keep(pred, xs) = (n = 0; for x in xs; if pred(x); n += 1; end; end; n)
apply(f, xs) = sum(map(f, xs))
collect_any(f, xs) = (out = []; for x in xs; push!(out, f(x)); end; s = 0.0; for y in out; s += y; end; s)
indexed(xs) = (s = 0.0; for (i, x) in enumerate(xs); s += i * x; end; s)
rows(f, a, b) = (s = 0.0; for (x, y) in zip(a, b); s += f(x, y); end; s)
end
