# grows.jl <facts|plain|verdict> : functions that call themselves with types that grow, all of the same definitions: a recursion by the
# stage's rule too, limited as in Julia. Each case is a set of queries; each of them is asked first, and after each other one. `verdict`:
# `fully_typed` of the query; else its inferred type in the runtime's own inference. A copy of the functions for each order.
include(joinpath(@__DIR__, "util.jl")); const MODE = ARGS[1]
MODE == "verdict" && Core.eval(Main, :(using TraitWorld))
const V = Vector
const CASES = [
  ("ends two deeper", :(p(x) = x isa Vector{Vector{Float64}} ? x : r([x]); r(y) = p(y); u(x) = p(x)[1][1] + 1.0), [(:u, Float64), (:p, Float64), (:r, V{Float64}), (:p, V{Float64}), (:r, V{V{Float64}}), (:p, V{V{Float64}})]),
  ("a number at the end", :(p(x) = x isa Vector{Vector{Float64}} ? x[1][1] : r([x]); r(y) = p(y); u(x) = p(x) + 1.0), [(:u, Float64), (:p, Float64), (:r, V{Float64}), (:p, V{Float64}), (:r, V{V{Float64}}), (:p, V{V{Float64}})]),
  ("a tuple grows to three", :(p(t::Tuple) = length(t) == 3 ? t : r((t..., 1.0)); r(t) = p(t); u(t) = k(Val(length(p(t)))); k(::Val{N}) where {N} = N), [(:u, Tuple{}), (:p, Tuple{}), (:r, Tuple{Float64}), (:p, Tuple{Float64}), (:r, NTuple{2,Float64}), (:p, NTuple{2,Float64})]),
  ("nested pairs", :(p(x) = x isa Pair{Pair{Int,Int},Int} ? x : r(x => 1); r(y) = p(y); u(x) = p(x).first.first + 1), [(:u, Int), (:p, Int), (:r, Pair{Int,Int}), (:p, Pair{Int,Int}), (:r, Pair{Pair{Int,Int},Int})]),
  ("flat, then its parts", :(p(x::Float64) = x; p(x::Vector) = r(x[1]); r(y) = p(y)), [(:p, V{V{Float64}}), (:r, V{Float64}), (:p, V{Float64}), (:p, Float64)]),
]
const N = Ref(0)
fresh(def) = (m = Module(Symbol(:G, N[] += 1)); MODE == "facts" && byfacts!(m); Core.eval(m, def); m)
ask(m, (f, T)) = MODE == "verdict" ? string(Base.invokelatest(verdict, getfield(m, f), Tuple{T})) : string(rt(getfield(m, f), (T,)))
MODE == "verdict" && Core.eval(Main, :(verdict(f, T) = isfullytyped(fully_typed(f, T)) ? "yes" : "no"))
global dep = 0; global wide = 0
for (name, def, qs) in CASES, q in qs
    first_ = Base.invokelatest(ask, fresh(def), q); after = String[]
    for q′ in qs
        q′ === q && continue
        m = fresh(def); Base.invokelatest(ask, m, q′); a = Base.invokelatest(ask, m, q); a == first_ || push!(after, string("after ", q′[1], "(", q′[2], "): ", a))
    end
    global wide += first_ == "no"; isempty(after) || (global dep += 1)
    println(rpad(name, 24), rpad(string(q[1], "(", q[2], ")"), 32), "first: ", first_, isempty(after) ? "" : "   ORDER " * join(after, "; "))
end
println("TOTAL ", sum(c -> length(c[3]), CASES), " queries, ", dep, " depend on what was asked before")
