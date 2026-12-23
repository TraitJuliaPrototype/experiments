# m368 (E-827): plain code's paths through the changed runtime, counted by instructions. `first.jl <part> <N>`:
# `types` makes N types, `calls` makes them and calls a specialized function of one instance per type (the lookup, the
# instance, the entry; the callee is interpreted), `methods` defines N methods of one function. N = 0 is the process alone.
Base.Experimental.@compiler_options compile=min optimize=0
const P, N = ARGS[1], parse(Int, ARGS[2])
g(x::T) where {T} = 1
V = Any[Val(i) for i in 1:(P == "methods" ? 1 : max(N, 1))]
P == "calls" && for v in V; Base.invokelatest(g, v); end
if P == "methods"; for i in 1:N; Core.eval(Main, :(m(::Val{$i}, ::Vector{T}, ::T) where {T} = $i)); end; N > 0 && Base.invokelatest(Base.invokelatest(getglobal, Main, :m), Val(1), [1], 1); end
