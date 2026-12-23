# w352b-review (E-813): the cost of a dynamic call of a constant's code, and of a first call. `ccost.jl <plain|lib>`
ARGS[1] == "lib" && @eval using RP
@noinline k1(x) = 1; @noinline k2(x) = 2
const G = Any[k1, k2]
loop(n) = (s = 0; for i in 1:n; s += (G[1 + (i & 1)](1))::Int; end; s)
loop(10)
t = minimum(@elapsed(loop(10^7)) for _ in 1:7) / 10^7 * 1e9
fr(::Val{k}) where {k} = Ref(k)[] + 1
fr(Val(0)); run_(r) = for k in r; Base.invokelatest(fr, Val(k)); end; run_(1:2)
u = minimum(@elapsed(run_((300j + 10):(300j + 209))) for j in 1:4) / 200 * 1e6
println("ccost: ", ARGS[1], ": constant's code ", round(t; digits = 2), " ns a call; first call ", round(u; digits = 0), " us")
