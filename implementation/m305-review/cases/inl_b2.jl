# As inl_a, but `outer` at GW^2 is compiled first, at a root, at the top level before any check (the control of inl_a).
# with its source, and `outer`, compiled at a root after the checks (inl_a, inl_fault) or before them (inl_b), inlines
# it. Printed: the calls of `gtwice` in `outer`'s code as code_typed shows it, `fully_typed(outer)`, the run.
struct GW{P}; x::P; end
gsz(w::GW) = 1
@inline gnext(w::GW) = D[] ? gtwice(GW(w)) : 0

@implement Grow GW{P} where {P}
outer(w) = gnext(w) + 0
function showouter()
    ci = code_typed(outer, (GW{GW{Int}},))[1][1]
    calls = [string(st) for st in ci.code if (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)) && occursin("gtwice", string(st))]
    println("outer at GW^2: ", isempty(calls) ? "no call of gtwice" : join(calls, "; "))
    println("fully typed outer at GW^2: ", isfullytyped(fully_typed(outer, (GW{GW{Int}},))))
end
precompile(outer, (GW{GW{Int}},))       # at the top level: inferred at a root, before any check
function act()
    
    v = gtwice(GW(1))                     # the checks: GW^1, GW^2 (gnext at GW^2 inferred in GW^2's check; GW^3 left)
    println("run of the root: ", v)
    Base.invokelatest(showouter)
    D[] = true
    return Base.invokelatest(outer, GW(GW(1)))
end
