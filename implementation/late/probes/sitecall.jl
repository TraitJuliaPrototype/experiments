# a dynamic call, averaged over 600 call sites: what one site's call costs depends on which other calls share its slots of the sites' cache, by addresses that differ in each process.
#   julia sitecall.jl <calls a site> [one|two]      one: a call of one argument, of a function known by name; two: `x + y` of boxed values
struct Aa; x::Any; end
const N = parse(Int, ARGS[1]); const two = length(ARGS) > 1 && ARGS[2] == "two"
f1(x) = x + 1
for i in 1:600
    @eval @noinline function $(Symbol(:g, i))(n); s = $(two ? 1.5 : 0); for i in 1:n; s = $(two ? :(Base.inferencebarrier(s) + Base.inferencebarrier(1)) : :(f1(Base.inferencebarrier(s)))); end; s; end
end
all_(n) = for i in 1:600; getglobal(Main, Symbol(:g, i))(n); end
Base.invokelatest(all_, 10); Base.invokelatest(all_, N)
