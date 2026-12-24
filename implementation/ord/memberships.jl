# memberships.jl <case>: what the membership `Measurement{Float64} <: FloatLike` answers before and after a caller is inferred (finding 661)
using Uncertain, Numerics, TraitWorld
const M = Measurement{Float64}; const V = Vector{M}; const X = Vector{Float64}
f(xs, ms) = linefit(xs, ms); g(xs, ms) = linefit(xs, ms); C = ARGS[1]
msg(g) = try string(g()) catch e; first(replace(sprint(showerror, e), r"\s+" => " "), 420) end
println("CASE ", C)
"prefit" in split(C, '+') && precompile(Numerics.fitted, (V, V))
"abs2" in split(C, '+') && precompile(x -> abs2(x) + abs2(x), (M,))
"pre" in split(C, '+') && precompile(f, (X, V))
println("  abs2 inferred in the session: ", Base.return_types(abs2, Tuple{M}))
println("  M <: FloatLike: ", Base.invokelatest(() -> M <: Numerics.FloatLike))
println("  hasmethod fitted(V, V): ", hasmethod(Numerics.fitted, Tuple{V,V}))
println("  a new use of the membership: ", msg(() -> Base.invokelatest(Numerics.fitted, V([M(1.0, 0.1), M(2.0, 0.1), M(4.0, 0.1)]), V([M(1.0, 0.1), M(2.0, 0.1), M(4.0, 0.2)]))))
println("  fully_typed(g): ", msg(() -> sprint(show, MIME"text/plain"(), fully_typed(g, (X, V)))))
