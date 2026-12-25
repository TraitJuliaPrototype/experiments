# n281 (E-981, findings 733, 739, 759; traits §14; `_recursion_grows`; compiler, `ClosedCheck.uncached`)
# project: TraitWorld
# The verdict of `fully_typed` does not depend on what was asked before in the session: neither where a function handed over calls the function it is
# handed to, nor where a recursion's types grow, so that Julia's limit applies: there the check for another entry starts empty. Fails on julia 308e704cce.
using TraitWorld
const K = Ref(0)
fresh(e) = (m = Module(Symbol(:G, K[] += 1)); Core.eval(m, e); m)
ask(m, (f, T)) = Base.invokelatest(() -> isfullytyped(fully_typed(getglobal(m, f), T)))
V = Vector{Float64}
hof = :(begin center(v) = map(x -> x - sum(v) / length(v), v); s(v) = map(w -> w[1] * 2, center(v)); f(v) = findall(x -> x > sum(v), v)
    total(vs) = sum(map(v -> sum(s(v)), vs)); found(vs) = findall(v -> length(f(v)) > 0, vs); cum(vs) = accumulate((a, v) -> a + sum(accumulate((b, x) -> b + x, v; init = 0.0)), vs; init = 0.0) end)
grows = :(begin p(t::Tuple) = length(t) == 4 ? t : r((t..., 1.0)); r(t) = p(t); u(t) = k(Val(length(p(t))))
    k(::Val{1}) = 1; k(::Val{2}) = "a"; k(::Val{3}) = :s; k(::Val{4}) = 4.0; k(::Val{5}) = 'c'; k(::Val{6}) = nothing; k(::Val{7}) = 1//2 end)
for (e, want, qs) in ((hof, true, [(:total, (Vector{V},)), (:found, (Vector{V},)), (:cum, (Vector{V},)), (:center, (V,)), (:s, (V,)), (:f, (V,))]),
                      (grows, nothing, [(:u, (Tuple{Float64},)), (:p, (Tuple{Float64},)), (:r, (NTuple{2,Float64},)), (:p, (NTuple{3,Float64},))]))
    alone = [ask(fresh(e), q) for q in qs]
    want === nothing || @assert all(==(want), alone) "$(qs[findall(!=(want), alone)]) not fully typed"
    for (i, q) in enumerate(qs), q2 in qs
        q2 === q && continue
        m = fresh(e); ask(m, q2); v = ask(m, q); @assert v == alone[i] "$q: $(alone[i]) asked first, $v after $q2"
    end
end
println("n281 a verdict by no order: OK")
