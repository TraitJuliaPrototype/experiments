# Gate (finding 467): what plain code pays for the question "can this application ask a set" does not grow with the paths of a type.
# `P{T,T}` nested 26 deep is 26 types and 2^26 paths: `Vector{T}` at run time, and inference of a call given `T`, take well
# under a second in plain Julia. No set is declared.      julia n193_shared_type_walk.jl
struct P{A,B} end
T = Int; for _ in 1:26; global T = P{T,T}; end
@noinline h(@nospecialize(T), x) = x + 1
Base.invokelatest(Core.apply_type, Vector, P{Int,Int}); Base.return_types(() -> h(Int, 1), ())
a = @elapsed Base.invokelatest(Core.apply_type, Vector, T)
g = Core.eval(Main, :(() -> h($(QuoteNode(T)), 1))); b = @elapsed Base.return_types(g, ())
println("Vector{T} ", round(a * 1e3, digits = 3), " ms; inference of h(T, 1) ", round(b * 1e3, digits = 3), " ms")
(a < 0.1 && b < 0.1) || error("n193_shared_type_walk: the walk follows every path")
println("n193_shared_type_walk: OK")
