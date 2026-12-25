# chains.jl facts|plain <case> : criterion (e). Chains of calls whose functions or types grow without end, and trees of them. Prints the time to infer the first call, how many
# instances of the module it made, and its type. `verdict`: `fully_typed` of the call (with the library). A case in a session of its own, under a time limit (chains.sh).
include("util.jl"); ARGS[1] == "verdict" && @eval using TraitWorld
module M end; latest(n) = Base.invokelatest(getglobal, M, n)
ARGS[1] == "facts" && byfacts!(M)
Core.eval(M, quote
a(x) = x + 1; b(x) = x * 2
const STOP = Ref(false)
wrap(g) = STOP[] ? 1 : wrap(x -> g(x))                          # f(g) = f(x -> g(x)), begun with another function
gen(itr) = STOP[] ? 1 : gen(Base.Generator(b, itr))             # f(itr) = f(Generator(b, itr))
genc(itr) = STOP[] ? 1 : genc((x + length(itr) for x in itr))   # the same with a closure of its own
alt1(g) = STOP[] ? 1 : alt2(x -> g(x)); alt2(g) = STOP[] ? 2 : alt1(x -> g(x) + 1)      # two alternating
mut1(g, n) = STOP[] ? 1 : sum(i -> mut2(x -> g(x) + i, i), 1:n); mut2(g, n) = STOP[] ? 2 : sum(i -> mut1(x -> g(x) * i, i), 1:n)     # through functions handed over
comp(g) = STOP[] ? 1 : comp(g ∘ a); fix(g) = STOP[] ? 1 : fix(Base.Fix1(g, 1)); tup(t) = STOP[] ? 1 : tup((x -> x + length(t), t...))
va(gs...) = STOP[] ? 1 : va(x -> x + length(gs), gs...); kw(; gs...) = STOP[] ? 1 : kw(; a = x -> x + length(gs), gs...)
kwf(; g = a) = STOP[] ? 1 : kwf(; g = x -> g(x)); typ(T) = STOP[] ? 1 : typ(Vector{T})
two(g, h) = STOP[] ? 1 : two(x -> h(x), x -> g(x)); nest(f, x) = STOP[] ? 1 : nest(y -> f((y, x)), (x, f))
mapmap(g, xs) = STOP[] ? sum(g, xs) : sum(x -> mapmap(y -> g(y) + x, xs), xs)
end)
# trees: a function that hands itself on with k functions of its own: a continuation wraps the one before it (cps), or holds a value that grows (held)
Core.eval(M, :(@noinline through(f, xs...) = f(xs...)))
for k in 1:10
    Core.eval(M, :($(Symbol(:thru, k))(g, x, n) = n == 0 ? 1 : $(Expr(:call, :+, 0, [:(through($(Symbol(:thru, k)), () -> (x, $i), (x,), n - 1)) for i in 1:k]...))))     # `held`, but each call through another function
    Core.eval(M, Expr(:block, [:(struct $(Symbol(:W, k, :_, i)){T}; x::T; end) for i in 1:k]...))      # the same by types: k wrappers of a value that grows
    Core.eval(M, :($(Symbol(:data, k))(w, x, n) = n == 0 ? 1 : $(Expr(:call, :+, 0, [:($(Symbol(:data, k))($(Symbol(:W, k, :_, i))(x), (x,), n - 1)) for i in 1:k]...))))
    Core.eval(M, :($(Symbol(:cps, k))(g, n) = n == 0 ? g(1) : $(Expr(:call, :+, 0, [:($(Symbol(:cps, k))(x -> g(x + $i), n - 1)) for i in 1:k]...))))
    Core.eval(M, :($(Symbol(:held, k))(g, x, n) = n == 0 ? 1 : $(Expr(:call, :+, 0, [:($(Symbol(:held, k))(() -> (x, $i), (x,), n - 1)) for i in 1:k]...))))
    Core.eval(M, :($(Symbol(:flat, k))(g, x, n) = n == 0 ? 1 : $(Expr(:call, :+, 0, [:($(Symbol(:flat, k))(() -> (x, $i), x, n - 1)) for i in 1:k]...))))
end
c = Symbol(ARGS[2]); f = latest(c); s = string(c); tf = typeof(latest(:a))
T = s == "gen" || s == "genc" ? (Vector{Int},) : startswith(s, "mut") ? (tf, Int) : s == "tup" ? (Tuple{},) : s in ("va", "kw", "kwf") ? () : s == "typ" ? (Type{Int},) :
    s == "two" ? (tf, typeof(latest(:b))) : s == "nest" ? (tf, Int) : s == "mapmap" ? (tf, Vector{Int}) : startswith(s, "cps") ? (tf, Int) : startswith(s, "held") || startswith(s, "thru") || startswith(s, "data") || startswith(s, "flat") ? (tf, Int, Int) : (tf,)
ask(f, T) = ARGS[1] == "verdict" ? (isfullytyped(fully_typed(f, T)) ? "fully typed" : "no") : rt(f, T)
Base.invokelatest(ask, latest(:a), (Int,)); t = @elapsed r = Base.invokelatest(ask, f, T)
n = sum(m -> count(!isnothing, Base.specializations(m)), Base.invokelatest(methods, f))
println("CHAIN ", rpad(ARGS[1], 6), rpad(s, 8), " ", lpad(round(t; digits = 2), 8), " s  ", lpad(n, 6), " instances of it   ", r)
