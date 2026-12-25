# jit.jl (J2): what one compile request costs. N trivial functions, each compiled at its first call; then N more
# compiled by one caller that invokes them all (no inlining).
const N = 300
now_() = ccall(:jl_hrtime, UInt64, ()) / 1e6
fs = [Core.eval(Main, :($(Symbol("f", i))(x) = x + $i)) for i in 1:N]
Base.invokelatest(fs[1], 1.0)                       # the first pays what any first compile pays
a = now_(); for f in fs[2:end]; Base.invokelatest(f, 1); end; b = now_()
println("one at a time: ", round((b - a) / (N - 1); digits = 3), " ms per function, ", N - 1, " functions")
gs = [Core.eval(Main, :(@noinline $(Symbol("g", i))(x) = x * $i)) for i in 1:N]
Core.eval(Main, :(h(x) = $(Expr(:call, :+, [:($(Symbol("g", i))(x)) for i in 1:N]...))))
a = now_(); Base.invokelatest(getglobal(Main, :h), 1); b = now_()
println("one caller of ", N, ": ", round((b - a) / N; digits = 3), " ms per function")
# functions with a little more in them: a loop and a string
ks = [Core.eval(Main, :(function $(Symbol("k", i))(v) s = 0.0; for x in v; s += x * $i; end; string(s) end)) for i in 1:60]
a = now_(); for k in ks; Base.invokelatest(k, [1.0, 2.0]); end; b = now_()
println("a loop and a string, one at a time: ", round((b - a) / 60; digits = 3), " ms per function")
