# hof.jl facts|plain : criterion (b). A function handed over calls the same function of Base with another one, in a module by facts or a plain one. For each case the outer
# call is asked first in the session: the type the runtime's inference keeps for it. WIDE: not concrete, nor a union of concrete types. BY ORDER: another type where
# the inner call is asked first (a second copy of the case).
include("util.jl")
module M end; latest(n) = Base.invokelatest(getglobal, M, n)
ARGS[1] != "plain" && byfacts!(M)
Core.eval(M, quote
use(x::Number) = float(x); use(x::Bool) = x ? 1.0 : 0.0; use(x::Nothing) = 0.0; use(x::Tuple) = first(x)
struct Pt{T}; x::T; end; struct Bx{K}; v::Float64; end
use(x::AbstractArray) = float(length(x) == 0 ? 0 : first(x))
end)
const CASES = [      # the inner call; the outer one, whose function calls `inner(v, w)` and uses its answer
  "map"          => (:(map(x -> x - w[1], v)),                       :(map(v -> use(inner(v, v)), vs))),
  "map, two arguments" => (:(map((x, y) -> x - y * w[1], v, v)),     :(map((v, u) -> use(inner(v, u)), vs, vs))),
  "map of map's array" => (:(map(x -> x - w[1], v)),                 :(map(v -> inner(v, v), vs))),
  "map, a tuple" => (:(map(x -> x - w[1], (v[1], v[2]))),            :(map(v -> use(inner(v, v)), (vs[1], vs[2])))),
  "mapreduce"    => (:(mapreduce(x -> x - w[1], +, v)),              :(mapreduce(v -> use(inner(v, v)), +, vs))),
  "mapreduce, init" => (:(mapreduce(x -> x - w[1], +, v; init = 0.0)), :(mapreduce(v -> use(inner(v, v)), +, vs; init = 0.0))),
  "sum"          => (:(sum(x -> x - w[1], v)),                       :(sum(v -> use(inner(v, v)), vs))),
  "sum, init"    => (:(sum(x -> x - w[1], v; init = 0.0)),           :(sum(v -> use(inner(v, v)), vs; init = 0.0))),
  "filter"       => (:(filter(x -> x > w[1], v)),                    :(filter(v -> use(inner(v, v)) > 0, vs))),
  "any"          => (:(any(x -> x > w[1], v)),                       :(any(v -> use(inner(v, v)) > 0, vs))),
  "all"          => (:(all(x -> x > w[1], v)),                       :(all(v -> use(inner(v, v)) > 0, vs))),
  "count"        => (:(count(x -> x > w[1], v)),                     :(count(v -> use(inner(v, v)) > 0, vs))),
  "broadcast"    => (:((x -> x - w[1]).(v)),                         :((v -> use(inner(v, v))).(vs))),
  "broadcast, fused" => (:((x -> x - w[1]).(v .+ 1) .* 2),           :((v -> use(inner(v, v))).(vs) .+ 1)),
  "foldl"        => (:(foldl((a, x) -> a + x * w[1], v; init = 0.0)), :(foldl((a, v) -> a + use(inner(v, v)), vs; init = 0.0))),
  "mapfoldl"     => (:(mapfoldl(x -> x - w[1], +, v)),               :(mapfoldl(v -> use(inner(v, v)), +, vs))),
  "accumulate"   => (:(accumulate((a, x) -> a + x * w[1], v)),       :(accumulate((a, v) -> a + use(inner(v, v)), vs; init = 0.0))),
  "findfirst"    => (:(findfirst(x -> x > w[1], v)),                 :(findfirst(v -> use(inner(v, v)) > 0, vs))),
  "findall"      => (:(findall(x -> x > w[1], v)),                   :(findall(v -> use(inner(v, v)) > 0, vs))),
  "maximum"      => (:(maximum(x -> x - w[1], v)),                   :(maximum(v -> use(inner(v, v)), vs))),
  "argmax"       => (:(argmax(x -> x - w[1], v)),                    :(argmax(v -> use(inner(v, v)), vs))),
  "sort, by"     => (:(sort(v; by = x -> x - w[1])),                 :(sort(vs; by = v -> use(inner(v, v))))),
  "sortperm, by" => (:(sortperm(v; by = x -> x - w[1])),             :(sortperm(vs; by = v -> use(inner(v, v))))),
  "comprehension" => (:([x - w[1] for x in v]),                      :([use(inner(v, v)) for v in vs])),
  "comprehension, if" => (:([x - w[1] for x in v if x > w[2]]),      :([use(inner(v, v)) for v in vs if use(inner(v, v)) > 0])),
  "generator"    => (:(sum(x - w[1] for x in v)),                    :(sum(use(inner(v, v)) for v in vs))),
  "Dict"         => (:(Dict(x => x - w[1] for x in v)),              :(Dict(i => inner(vs[i], vs[i]) for i in eachindex(vs)))),
  "ntuple"       => (:(ntuple(i -> v[i] - w[1], 3)),                 :(ntuple(i -> use(inner(vs[i], vs[i])), 2))),
  "get!"         => (:(get!(() -> w[1], Dict(1 => 1.0), 2)),         :(get!(() -> use(inner(vs[1], vs[1])), Dict(1 => 1.0), 2))),
  "three deep"   => (:(map(x -> sum(map(y -> y * x - w[1], v)), v)), :(map(v -> use(inner(v, v)), vs))),
  "four deep"    => (:(sum(j -> sum(k -> sum(l -> v[j] * w[k] - v[l], 1:2), 1:2), 1:2)), :(sum(i -> inner(vs[i], vs[i]), 1:2))),
  "four deep, map" => (:(map(x -> sum(map(y -> sum(map(z -> x * y - z, v)), w)), v)), :(map(v -> use(inner(v, v)), vs))),
  "mean, cov"    => (:((m = sum(v) / length(v); sum(map((a, b) -> (a - m) * (b - w[1]), v, v)))), :(map(v -> inner(v, v), vs))),
  "map, constructors" => (:(map(Pt{Tuple{Float64,Int}}, map(x -> (x, 1), v))), :(map(Bx{K}, vs)), :(Bx{K}(v::Vector{Float64}) = Bx{K}(first(inner(v, v)).x[1]))),
  "map, in a constructor" => (:(map(x -> x - w[1], v)),              :(map(Bx{K}, vs)), :(Bx{K}(v::Vector{Float64}) = Bx{K}(first(inner(v, v))))),
  "a wrapper of one's own" => (:(each(x -> x - w[1], v)),            :(each(v -> use(inner(v, v)), vs))),
]
Core.eval(M, :(each(f, xs) = map(x -> f(x), xs)))       # the function handed on is what a closure of one definition captures
V = Vector{Float64}; VV = Vector{V}; bad = 0; dep = 0; K = 0
# hof.jl verdict : the same by `fully_typed`, the program's check (with the library): its verdict of the outer call, asked first; and in the second copy, after the inner call's
const VERDICT = ARGS[1] == "verdict"
VERDICT && @eval using TraitWorld
answer(f, T) = VERDICT ? (isfullytyped(fully_typed(f, T)) ? "fully typed" : "no") : rt(f, T)
nm(x) = replace(string(x), r"Bx\{\d+\}" => "Bx")
fine(x) = x isa String ? x == "fully typed" : narrow(x)
for (name, (a, b, more...)) in CASES
    def() = (global K += 1; local inner = Symbol(:inner, K); local outer = Symbol(:outer, K);
             sub(e) = e isa Expr ? Expr(e.head, map(sub, e.args)...) : e === :inner ? inner : e === :K ? K : e;
             Core.eval(M, :($inner(v, w) = $a)); foreach(e -> Core.eval(M, sub(e)), more); Core.eval(M, :($outer(vs) = $(sub(b)))); (inner, outer))
    inner, outer = def(); inner2, outer2 = def()
    ask(n, T) = Base.invokelatest(answer, latest(n), T)
    o = ask(outer, (VV,)); i = ask(inner2, (V, V)); o2 = ask(outer2, (VV,))      # the outer first; and in a second copy, the inner first
    w = !fine(o); global bad += w; global dep += nm(o) != nm(o2)
    println(rpad(name, 24), w ? "WIDE  " : "      ", nm(o) != nm(o2) ? "BY ORDER  " : "          ", rpad(o, 46), nm(o) != nm(o2) ? " the inner first: $o2" : "")
end
println("TOTAL wide: ", bad, ", another type with the inner first: ", dep, ", of ", length(CASES))
