# stale.jl: does a member of an inference cycle end when the code of another member ends? A session: a leaf is defined again (or a more specific method is added) and each entry is asked
# again; the answer of code compiled anew (a fresh module with the last definitions) is the right one.
bodies = Dict(
 :plain  => ("B(n) = n == 0 ? leaf(n) : A(n - 1)", "A(n) = n == 0 ? 0 : B(n - 1)"),
 :nospec => ("@noinline B(@nospecialize(n)) = n == 0 ? leaf(n) : A((n::Int) - 1)", "@noinline A(n) = n == 0 ? 0 : B(n - 1)"),
 :vararg => ("@noinline B(n...) = n[1] == 0 ? leaf(n[1]) : A(n[1] - 1)", "@noinline A(n) = n == 0 ? 0 : B(n - 1)"),
 :selfwide => ("@noinline B(@nospecialize(n)) = n == 0 ? leaf(n) : B((n::Int) - 1)", "A(n) = B(n)"),
 :three  => ("@noinline B(@nospecialize(n)) = n == 0 ? leaf(n) : C((n::Int) - 1); @noinline C(n) = n == 0 ? 7 : A(n - 1)", "@noinline A(n) = n == 0 ? 0 : B(n - 1)"),
)
ans(M, k) = Any[(try string(typeof(x), " ", x) catch e; string(typeof(e)) end) for x in (try Any[Base.invokelatest(g(M, :A), k), Base.invokelatest(g(M, :B), k), only(Base.return_types(g(M, :A), (Int,)))] catch e; Any[e] end)]
g(M, n) = Base.invokelatest(getglobal, M, n)
bad = 0
for (name, (b, a)) in sort!(collect(bodies); by = first), change in ("leaf(n) = \"new\"", "leaf(n::Int) = \"new\""), k in 1:6, first in (:A, :B)
    mk(l...) = (M = Module(:M); Core.eval(M, :(using Base)); for s in (l..., b, a); include_string(M, s); end; M)
    M = mk("leaf(n) = 1"); Base.invokelatest(g(M, first), k); Base.invokelatest(g(M, :A), k); Base.invokelatest(g(M, :B), k)
    include_string(M, change); x = ans(M, k); y = ans(mk("leaf(n) = 1", change), k)
    x == y || (global bad += 1; println("STALE ", name, "  ", change, "  k=", k, " first ", first, "  now ", x, "  right ", y))
end
println("SUM stale ", bad)
