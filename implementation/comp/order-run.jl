# order-run.jl <case> : `f(xs, ms) = linefit(xs, ms)` called in a fresh session, after different things were inferred or run (finding 661).
using Uncertain, Numerics
const C = ARGS[1]; const M = Measurement{Float64}; const V = Vector{M}; const X = Vector{Float64}
f(xs, ms) = linefit(xs, ms)
ms = M[M(1.0, 0.1), M(3.0, 0.2), M(2.0, 0.1)]; xs = [0.0, 1.0, 2.0]
C == "types" && println(Base.return_types(f, Tuple{X,V}))
C == "fitted" && Numerics.fitted(ms, ms)
C == "fitted-types" && println(Base.return_types(Numerics.fitted, Tuple{V,V}))
C == "linefit" && linefit(xs, ms)
C == "plus" && ms[1] + ms[2]
C == "mean" && mean(ms)
C == "floats" && (ms = [1.0, 3.0, 2.0])
C == "ownvec" && (global f(xs, ms) = Numerics.fitted(ms, ms))
C == "inferonly" && precompile(f, (X, V))
t = time(); r = try Base.invokelatest(f, xs, ms); "right" catch e; "RAISES " * first(replace(sprint(showerror, e), r"\s+" => " "), 300) end
println("CASE\t", C, "\t", round(time() - t; digits = 1), " s\t", r)
again = try Base.invokelatest(f, xs, ms); "right" catch e; "raises" end; g(xs, ms) = linefit(xs, ms); other = try Base.invokelatest(g, xs, ms); "right" catch e; "raises" end
println("AGAIN\t", C, "\tthe same call ", again, "\tanother caller ", other)
