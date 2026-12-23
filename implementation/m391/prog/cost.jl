# m391 (E-849): what holding interrupts and rooting emitted code cost. Seconds, one process.   julia -t 1,0 cost.jl
using RP
using RP: run1, nspf, nspg
ts = Pair{String,Float64}[]
note(what, t) = push!(ts, what => t)
# the first call of plain functions of Base
fs = Any[() -> sort([3.0, 1.0, 2.0]; rev = true), () -> string(1.5, "a", :b, [1, 2]), () -> Dict(i => string(i) for i in 1:5), () -> replace("abcabc", r"b." => "x"),
    () -> sprint(show, MIME("text/plain"), rand(3, 3)), () -> split("a,b,c", ','), () -> parse(Float64, "1.5e3"), () -> reduce(hcat, [rand(3) for _ in 1:3]), () -> unique(rand(1:5, 20)),
    () -> mapreduce(x -> x^2, +, 1:10; init = 0.0), () -> BigInt(3)^50, () -> cumsum(rand(10)), () -> sprint(print, Set([1, 2])), () -> foldl((a, b) -> a * b, 1.0:5.0), () -> findall(>(2), [1, 2, 3, 4])]
note("first call, 15 functions", @elapsed(begin; foreach(f -> Base.invokelatest(f), fs); end))
# many small functions of the session
for k in 1:400; @eval $(Symbol(:p, k))(x) = (s = x; for i in 1:3; s = muladd(s, i, $k); end; string(s)); end
note("first run, 400 small functions", @elapsed(begin; for k in 1:400; Base.invokelatest(getfield(Main, Symbol(:p, k)), 1.0); end; end))
bs = [Meta.parse("begin; local s = 0; for i in 1:3; s += i + $k; end; s; end") for k in 1:400]
note("400 blocks", @elapsed(begin; foreach(b -> Core.eval(Main, b), bs); end))
note("inference alone, 6 functions", @elapsed(begin; for (f, t) in ((Base.sort!, (Vector{Float32},)), (Base.show, (IOBuffer, MIME"text/plain", Matrix{Float32})), (Base.print_matrix, (IOBuffer, Matrix{Float32})), (Base.replace, (String, Pair{Regex,String})), (Base.hvcat, (Int, Float32, Float64)), (Base.stat, (String,))); Base.return_types(f, t); end; end))
note("first uses of 200 passing members", @elapsed(begin; for k in 1:200; run1(nspg, Val(k)); end; end))
note("first uses of 100 failing members", @elapsed(begin; for k in 1:100; run1(nspf, Val(k)); end; end))
note("using Pkg", @elapsed(begin; Core.eval(Main, :(using Pkg)); end))
g(x) = x + 1; h(xs) = (s = 0; for x in xs; s += Base.invokelatest(g, x)::Int; end; s); h([1]); note("10^6 dynamic calls", @elapsed(begin; h(1:10^6); end))
for (w, t) in ts; println("cost: ", rpad(w, 36), " ", round(1000t; digits = 1)); end
