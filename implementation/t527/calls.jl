# t527 (finding 559): a call at a value of a union, inside a tuple or of many types, whose methods stay the same while one's part of the call grows.    calls.jl
using TraitWorld
mutable struct Hx{V}; x::V; end
const TS = (:A, :B, :C, :D, :E, :F)
const ROWS = [
 ("a tuple, grown at one place", "Tuple{Union{A,B},Int}", "(B(2),1)", "Tuple{Q,Int}", ["Q A"], ["Q B"]),
 ("a tuple of two unions", "Tuple{Union{A,B},Union{A,B}}", "(B(2),B(1))", "Tuple{Q,Q}", ["Q A"], ["Q B"]),
 ("a tuple, or nothing", "Tuple{Union{Nothing,A},Union{A,B}}", "(A(2),B(1))", "Tuple{Union{Nothing,Q},Union{Nothing,Q}}", ["Q B"], ["Q A"]),
 ("many types", "Union{A,B,C,D,E,F}", "B(2)", "Q", ["Q A"], ["Q B"]),
 ("many types, or nothing", "Union{Nothing,A,B,C,D,E,F}", "B(2)", "Union{Nothing,Q}", ["Q A"], ["Q B"]),
 ("two types", "Union{A,B}", "B(2)", "Q", ["Q A"], ["Q B"]),
 ("a vector", "Union{Vector{A},Vector{B}}", "[B(2)]", "Vector{<:Q}", ["Q A"], ["Q B"]),
 ("an abstract element", "Vector{<:Union{A,B}}", "[B(2)]", "Vector{<:Q}", ["Q A"], ["Q B"])]
for (n, V, x, T, d1, d2) in ROWS, k in 1:3
    M = Core.eval(Main, :(module $(gensym(:M)); using TraitWorld; import Main: Hx; end))
    ev(s) = include_string(M, s)
    foreach(t -> ev("struct $t; v::Int; end"), TS); ev("@trait Q"); foreach(d -> ev("@implement $d"), d1)
    ev(k == 1 ? "g(x::$T) = 1; g(x) = 2" : k == 2 ? "@noinline g(x::$T) = 1; @noinline g(x) = 2" : "g(x::$T, y::Int) = 1; g(x, y) = 2")
    src = k == 3 ? "r -> g(r.x, 1)" : "r -> g(r.x)"; f = ev(src); r = ev("Hx{$V}($x)")
    b = Base.invokelatest(f, r); foreach(d -> ev("@implement $d"), d2); o = Base.invokelatest(f, r); w = Base.invokelatest(ev(src), r)
    println(rpad("$n $k", 36), " before $b  ", o === w ? "right" : "WRONG after: $o, wanted $w")
end
