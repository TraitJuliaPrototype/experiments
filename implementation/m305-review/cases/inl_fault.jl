# The call left, in code a run reaches: `gnext` is declared inline, so the code GW^2's check infers for it is kept
# with its source, and `outer`, compiled at a root after the checks (inl_a, inl_fault) or before them (inl_b), inlines
# it. Printed: the calls of `gtwice` in `outer`'s code as code_typed shows it, `fully_typed(outer)`, the run.
struct GW{P}; x::P; end
gsz(w::GW) = 1
@inline gnext(w::GW) = D[] ? gtwice(GW(w)) : 0
gnext(w::GW{GW{GW{Int}}}) = "a String"   # GW^3 fails its check; gtwice does not reach it
@implement Grow GW{P} where {P}
outer(w) = gnext(w) + 0
function showouter()
    ci = code_typed(outer, (GW{GW{Int}},))[1][1]
    calls = [string(st) for st in ci.code if (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)) && occursin("gtwice", string(st))]
    println("outer at GW^2: ", isempty(calls) ? "no call of gtwice" : join(calls, "; "))
    println("fully typed outer at GW^2: ", isfullytyped(fully_typed(outer, (GW{GW{Int}},))))
end
function act()
    
    v = gtwice(GW(1))                     # the checks: GW^1, GW^2 (gnext at GW^2 inferred in GW^2's check; GW^3 left)
    println("run of the root: ", v)
    Base.invokelatest(showouter)
    D[] = true
    return Base.invokelatest(outer, GW(GW(1)))
end
