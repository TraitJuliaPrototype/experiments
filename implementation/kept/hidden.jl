# hidden.jl: a verdict where a recursion's types grow, after a question that made its code beside other code (finding 860). For each pair of calls of
# rec's cases (../rec/grows.jl, n281): a program that makes the second and then the first is asked, then the first call alone; and the first call after the second alone.
# "alone" is the answer of a check from nothing.   hidden.jl
using TraitWorld
const K = Ref(0)
fresh(e) = (m = Module(Symbol(:G, K[] += 1)); Core.eval(m, e); m)
ask(m, f, T) = Base.invokelatest(() -> isfullytyped(fully_typed(getglobal(m, f), T)))
const CASES = [
  (:(begin p(t::Tuple) = length(t) == 4 ? t : r((t..., 1.0)); r(t) = p(t); u(t) = k(Val(length(p(t))))
    k(::Val{1}) = 1; k(::Val{2}) = "a"; k(::Val{3}) = :s; k(::Val{4}) = 4.0; k(::Val{5}) = 'c'; k(::Val{6}) = nothing; k(::Val{7}) = 1//2 end),
    [(:u, Tuple{Float64}), (:p, Tuple{Float64}), (:r, NTuple{2,Float64}), (:p, NTuple{3,Float64})]),
  (:(begin p(x) = x isa Vector{Vector{Float64}} ? x : r([x]); r(y) = p(y); u(x) = p(x)[1][1] + 1.0 end), [(:u, Float64), (:p, Float64), (:r, Vector{Float64}), (:p, Vector{Float64})]),
  (:(begin p(x) = x isa Pair{Pair{Int,Int},Int} ? x : r(x => 1); r(y) = p(y); u(x) = p(x).first.first + 1 end), [(:u, Int), (:p, Int), (:r, Pair{Int,Int}), (:p, Pair{Int,Int})])]
bad = 0; n = 0
for (e, qs) in CASES, (f, T) in qs
    alone = ask(fresh(e), f, (T,))
    for (g, S) in qs
        (g, S) == (f, T) && continue
        m = fresh(e); Core.eval(m, :(main(a::$S, b::$T) = ($g(a); $f(b); 0))); ask(m, :main, (S, T)); after = ask(m, f, (T,))
        m = fresh(e); ask(m, g, (S,)); two = ask(m, f, (T,))
        global n += 1; (after == alone == two) || (global bad += 1; println("DIFFERENT $f($T): alone $alone, after a program with $g($S) before it $after, after $g($S) $two"))
    end
end
println("hidden: $n pairs, $bad different")
